// Báo trước khi dự báo sóng lớn tới mức cảng có thể cấm tàu, trong ba ngày tới.
// Tin luôn ghi rõ đây là dự báo. Tin cấm tàu thật chỉ lấy từ thông báo của cảng, xem push_alert.js.
//
// Cùng cách tính với lib/features/home/data/sea_forecast.dart: ngày nào cả ba nguồn đều thấy sóng ban ngày
// từ mức chủ app đặt (2 m) trở lên. Thử lại 12/12/2026 – 1/1/2027: trúng cả 6 ngày cảng không xuất tàu, không báo thừa.

const { fmt, fmtEn } = require('./port_notice');
const { FS_BASE, sendAlert } = require('./send_push');
const { isNight } = require('./partner_alert');

const MODELS = ['ecmwf_wam025', 'gwam', 'ncep_gfswave025'];
const URL_SEA = `https://marine-api.open-meteo.com/v1/marine?${new URLSearchParams({
  latitude: '15.30', longitude: '108.98', hourly: 'wave_height', models: MODELS.join(','),
  forecast_days: '4', timezone: 'Asia/Ho_Chi_Minh',
})}`;
const ROUGH_WAVE = 2;
const PORT_PHONE = '0255 3626 431';

const dm = iso => fmt(iso).slice(0, 5);
const dmEn = iso => fmtEn(iso).slice(0, -5);
const addDays = (iso, n) => new Date(Date.parse(iso) + n * 86400e3).toISOString().slice(0, 10);

/** Sóng cao nhất từ 5 giờ đến 18 giờ của từng ngày, theo từng nguồn, ECMWF đứng đầu. */
function seaDays({ hourly }) {
  const tops = {};
  for (const m of MODELS) {
    const days = {};
    (hourly[`wave_height_${m}`] || []).forEach((v, i) => {
      const hour = Number(hourly.time[i].slice(11, 13));
      if (typeof v === 'number' && hour >= 5 && hour <= 18) (days[hourly.time[i].slice(0, 10)] ||= []).push(v);
    });
    for (const [date, values] of Object.entries(days)) {
      // Thiếu nhiều giờ, hoặc ngày đó không có ECMWF, thì không dùng.
      if (values.length < 10 || (m !== MODELS[0] && !tops[date])) continue;
      (tops[date] ||= []).push(Math.max(...values));
    }
  }
  return Object.entries(tops).map(([date, waves]) => ({ date, waves })).sort((a, b) => a.date.localeCompare(b.date));
}

/** Cảng đã báo không xuất tàu ngày này rồi thì không cần đoán nữa. */
function portSaidNo(schedule, date) {
  const ban = schedule.port_ban;
  return !!ban && ban.kind === 'ban' && (!ban.from || ban.from <= date) && (!ban.until || date <= ban.until);
}

/** "ngày 03/01", "03/01 – 05/01", "03/01, 05/01". */
function dateText(dates, f, one) {
  if (dates.length === 1) return `${one}${f(dates[0])}`;
  const first = dates[0], last = dates[dates.length - 1];
  return addDays(first, dates.length - 1) === last ? `${f(first)} – ${f(last)}` : dates.map(f).join(', ');
}

/**
 * Mỗi ngày gửi nhiều nhất một tin, và chỉ khi có thêm ngày chưa báo. Ban đêm thì để 7 giờ sáng.
 * @param {{dates:string[], on:string}|null} told  những ngày đã báo và ngày gửi tin gần nhất
 * @returns {{alert:object|null, told:object|null}}
 */
function decideSea(told, days, schedule, todayIso, vnHour, limit = ROUGH_WAVE) {
  const keep = { alert: null, told };
  const rough = days.filter(d => d.date > todayIso && d.date <= addDays(todayIso, 3)
    && d.waves.every(w => w >= limit) && !portSaidNo(schedule, d.date));
  const known = (told && told.dates) || [];
  if (isNight(vnHour) || (told && told.on === todayIso) || rough.every(d => known.includes(d.date))) return keep;
  const dates = rough.map(d => d.date), high = Math.max(...rough.map(d => d.waves[0])).toFixed(1);
  return {
    told: { dates: [...new Set([...known.filter(d => d >= todayIso), ...dates])].sort(), on: todayIso },
    alert: {
      kind: 'sea',
      title: `Có thể cấm tàu ${dateText(dates, dm, 'ngày ')}`,
      body: `Dự báo sóng cao ${high.replace('.', ',')} m. Đây chưa phải thông báo của cảng Sa Kỳ. Hỏi cảng: ${PORT_PHONE}.`,
      title_en: `Ferries may stop ${dateText(dates, dmEn, 'on ')}`,
      body_en: `Waves up to ${high} m expected. This is a forecast, not a notice from Sa Kỳ port. Ask the port: ${PORT_PHONE}.`,
    },
  };
}

const getJson = async url => {
  const resp = await fetch(url, { signal: AbortSignal.timeout(20000) });
  if (!resp.ok) throw new Error(`mã ${resp.status}`);
  return resp.json();
};

/** Mức sóng chủ app đặt trong trang quản trị. Chưa đặt hoặc không đọc được thì 2 m. */
async function roughWave() {
  try {
    return Number((await getJson(`${FS_BASE}/settings/app`)).fields.rough_wave.stringValue) || ROUGH_WAVE;
  } catch {
    return ROUGH_WAVE;
  }
}

/**
 * Xem dự báo và gửi tin nếu cần.
 * @returns {Promise<object|null>} những ngày đã báo cần ghi lại, null nếu không có gì mới.
 */
async function main(schedule, { usePush = true, now = Date.now() } = {}) {
  const vn = new Date(now + 7 * 3600e3);
  const { alert, told } = decideSea(
    schedule.sea_told, seaDays(await getJson(URL_SEA)), schedule,
    vn.toISOString().slice(0, 10), vn.getUTCHours(), await roughWave());
  if (!alert) {
    console.log('Dự báo sóng: không có tin mới.');
    return null;
  }
  console.log(`Dự báo: ${alert.title} — ${alert.body}`);
  return usePush && (await sendAlert(alert)) ? told : null;
}

module.exports = { seaDays, decideSea, main };
