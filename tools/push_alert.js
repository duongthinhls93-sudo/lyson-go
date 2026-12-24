// Quyết định có gửi thông báo đẩy hay không.
//
// So trạng thái tàu bây giờ với TIN ĐÃ BÁO gần nhất (ferries.json → notified),
// không so với lần lấy lịch trước. Nhờ vậy:
// - Mỗi tin chỉ báo một lần, dù kiểm tra 10 phút một lần.
// - Gửi lỗi thì lần kiểm tra sau gửi lại, không mất tin.
// - Tàu chạy lại sau nhiều bước trung gian vẫn được báo.

const { fmt, fmtEn, summaryEn } = require('./port_notice');

/** Trước giờ này (giờ Việt Nam) cảng còn có thể đăng lệnh cấm cho hôm nay. */
const MORNING_NOTICE_HOUR = 6;

/**
 * Trạng thái rút gọn của một bản lịch tàu.
 * group: 'stop' = đang/sắp ngừng, 'run' = chạy/sắp chạy lại, null = chưa rõ.
 */
function stateOf(schedule, todayIso) {
  if (!schedule || !schedule.sea_status) return { kind: 'unknown', group: null, key: null };
  const ban = schedule.port_ban;
  if (ban && ban.kind === 'ban') {
    // Theo ngày cấm, không theo link ảnh: cảng đăng lại cùng nội dung thì không báo lặp.
    const id = ban.from || ban.until ? `${ban.from || ''}|${ban.until || ''}` : ban.image || '';
    // Cảng thêm hoặc đổi ngày dự kiến có tàu thì là tin mới.
    const plan = ban.expectedDate ? `|${ban.expectedDate}` : '';
    return { kind: 'ban', group: 'stop', key: `ban|${id}${plan}` };
  }
  const { level, topic } = schedule.sea_status;
  // Đổi lịch là tàu vẫn chạy: tin đổi lịch báo riêng, xem decideAlert.
  if (level === 'ok' || topic === 'change') return { kind: 'ok', group: 'run', key: 'ok' };
  const resume = schedule.port_resume;
  if (resume && (!resume.from || !todayIso || resume.from >= todayIso)) {
    return { kind: 'resume_notice', group: 'run', key: `resume|${resume.from || resume.image || ''}` };
  }
  if (level === 'suspended') return { kind: 'no_trips', group: 'stop', key: 'no_trips' };
  return { kind: 'other', group: null, key: null };
}

function todayTrips(schedule, todayIso) {
  const day = (schedule.days || []).find(d => d.date === todayIso);
  if (!day || day.suspended) return '';
  const times = [...new Set(day.ferries.filter(f => f.from === 'Sa Kỳ').map(f => f.depart))].sort();
  return times.join(', ');
}

/**
 * @param {{group:string,key:string,change?:string}|null} notified  tin đã báo gần nhất;
 *   change: lần đổi lịch đã báo
 * @param {object} next  lịch tàu mới
 * @param {string} todayIso
 * @param {number} vnHour  giờ Việt Nam hiện tại (0–23)
 * @returns {{alert:{title:string,body:string,title_en:string,body_en:string,kind:string}|null, notified:object|null}}
 *   notified: trạng thái cần ghi lại (sau khi gửi xong, nếu có alert).
 */
function decideAlert(notified, next, todayIso, vnHour) {
  const main = decideRunning(notified, next, todayIso, vnHour);
  const told = main.notified;
  const c = next.port_change;
  const key = c ? (c.from ? `${c.from}|${c.until || ''}` : c.image) : null;
  if (!key || !told || told.change === key) return main;
  // Tin chạy lại đã nói luôn các chuyến. Tin cấm tàu thì gửi trước, lần kiểm tra sau mới tới tin đổi lịch.
  if (main.alert) return main.alert.kind === 'resume' ? { ...main, notified: { ...told, change: key } } : main;
  return {
    notified: { ...told, change: key },
    alert: {
      kind: 'change',
      title: c.summary,
      body: `${c.detail} Cần kiểm tra lại với cảng Sa Kỳ.`,
      title_en: summaryEn(c),
      body_en: `${c.detail_en} Please check with Sa Kỳ port.`,
    },
  };
}

/** Tin tàu ngừng, sắp chạy lại hoặc đã chạy lại. */
function decideRunning(notified, next, todayIso, vnHour) {
  const s = stateOf(next, todayIso);
  const keep = { alert: null, notified };
  if (!s.key || (notified && notified.key === s.key)) return keep;
  const mark = { group: s.group, key: s.key, ...(notified && notified.change ? { change: notified.change } : {}) };
  const check = ' Cần kiểm tra lại với cảng Sa Kỳ.';
  const checkEn = ' Please check with Sa Kỳ port.';

  if (s.kind === 'ban') {
    const ban = next.port_ban;
    const startsLater = next.sea_status.level !== 'suspended';
    return {
      notified: mark,
      alert: {
        kind: 'ban',
        title: startsLater ? 'Tàu Sa Kỳ – Lý Sơn sắp ngừng chạy' : 'Tàu Sa Kỳ – Lý Sơn: không xuất tàu',
        body: `${ban.summary}.${check}`,
        title_en: startsLater ? 'Sa Kỳ – Lý Sơn ferries will stop soon' : 'Sa Kỳ – Lý Sơn: no ferries',
        body_en: `${summaryEn(ban)}.${checkEn}`,
      },
    };
  }

  if (s.kind === 'no_trips') {
    // Đã báo ngừng rồi thì "không có chuyến" không phải tin mới.
    if (!notified || notified.key !== 'ok') return keep;
    return {
      notified: mark,
      alert: {
        kind: 'no_trips',
        title: 'Trang cảng không có chuyến tàu nào',
        body: `Tàu Sa Kỳ – Lý Sơn có thể đang tạm dừng.${check}`,
        title_en: 'The port lists no ferries',
        body_en: `Sa Kỳ – Lý Sơn ferries may be suspended.${checkEn}`,
      },
    };
  }

  if (s.kind === 'resume_notice') {
    if (!notified || notified.key === 'ok') return keep;
    const { expected, from } = next.port_resume;
    return {
      notified: mark,
      alert: {
        kind: 'resume',
        title: !expected
          ? 'Tàu Sa Kỳ – Lý Sơn sắp chạy lại'
          : from
            ? `Dự kiến có tàu Sa Kỳ – Lý Sơn vào ngày ${fmt(from)}`
            : 'Tàu Sa Kỳ – Lý Sơn dự kiến chạy lại',
        body: `${next.port_resume.summary}.${check}`,
        title_en: !expected
          ? 'Sa Kỳ – Lý Sơn ferries will run again soon'
          : from
            ? `Sa Kỳ – Lý Sơn ferries expected on ${fmtEn(from)}`
            : 'Sa Kỳ – Lý Sơn ferries expected to run again',
        body_en: `${summaryEn(next.port_resume)}.${checkEn}`,
      },
    };
  }

  // Hôm nay có chuyến trở lại.
  if (!notified) return { alert: null, notified: mark };
  const resume = next.port_resume;
  const confirmed = !!resume && !resume.expected;
  // Mới chỉ thấy lịch chuyến (hoặc "dự kiến"): sáng sớm cảng vẫn có thể cấm tàu,
  // nên chờ hết giờ cảng hay cập nhật rồi mới báo là chạy lại.
  if (!confirmed && vnHour < MORNING_NOTICE_HOUR) return keep;
  const trips = todayTrips(next, todayIso);
  return {
    notified: mark,
    alert: {
      kind: 'resume',
      title: 'Tàu Sa Kỳ – Lý Sơn chạy lại',
      body: `Trang cảng đã có chuyến tàu trở lại.${trips ? ` Sa Kỳ → Lý Sơn hôm nay: ${trips}.` : ''}${check}`,
      title_en: 'Sa Kỳ – Lý Sơn ferries are running again',
      body_en: `The port lists ferries again.${trips ? ` Sa Kỳ → Lý Sơn today: ${trips}.` : ''}${checkEn}`,
    },
  };
}

module.exports = { decideAlert, stateOf, MORNING_NOTICE_HOUR };
