// Quyết định có gửi thông báo đẩy hay không.
//
// So trạng thái tàu bây giờ với TIN ĐÃ BÁO gần nhất (ferries.json → notified),
// không so với lần lấy lịch trước. Nhờ vậy:
// - Mỗi tin chỉ báo một lần, dù kiểm tra vài phút một lần.
// - Gửi lỗi thì lần kiểm tra sau gửi lại, không mất tin.
// - Tàu chạy lại sau nhiều bước trung gian vẫn được báo.

const { fmt, fmtEn, summaryEn } = require('./port_notice');

/** Ngày trong tin chỉ cần ngày và tháng. */
const dm = iso => fmt(iso).slice(0, 5);
const dmEn = iso => fmtEn(iso).slice(0, -5);

/** Cấm tàu những ngày nào, ngày nào dự kiến có tàu. Viết gọn để đọc được ngay trên màn hình khoá. */
function banText({ from, until, untilFurtherNotice, expectedDate }) {
  const vi = from && until === from ? `Ngày ${dm(from)}.`
    : from && until ? `Từ ${dm(from)} đến hết ${dm(until)}.`
    : from ? `Từ ${dm(from)}${untilFurtherNotice ? ' đến khi có thông báo mới' : ''}.`
    : until ? `Đến hết ${dm(until)}.`
    : 'Đến khi có thông báo mới.';
  const en = from && until === from ? `On ${dmEn(from)}.`
    : from && until ? `From ${dmEn(from)} to the end of ${dmEn(until)}.`
    : from ? `From ${dmEn(from)}${untilFurtherNotice ? ' until further notice' : ''}.`
    : until ? `Until the end of ${dmEn(until)}.`
    : 'Until further notice.';
  return expectedDate
    ? [`${vi} Dự kiến có tàu ${dm(expectedDate)}.`, `${en} Ferries expected on ${dmEn(expectedDate)}.`]
    : [vi, en];
}

/** Mới chỉ thấy lịch chuyến thì tới giờ này (giờ Việt Nam) mới báo: trước đó cảng còn hay đăng lệnh cấm. */
const MORNING_NOTICE_HOUR = 5;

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

/**
 * Các chuyến Sa Kỳ → Lý Sơn khách còn kịp đi: chuyến chưa chạy của hôm nay, hết thì của ngày kế có tàu.
 * @returns {{date:string, times:string, today:boolean}|null}
 */
function nextTrips(schedule, todayIso, vnMinutes) {
  for (const day of [...(schedule.days || [])].sort((a, b) => a.date.localeCompare(b.date))) {
    if (day.date < todayIso || day.suspended) continue;
    const today = day.date === todayIso;
    const times = [...new Set(day.ferries.filter(f => f.from === 'Sa Kỳ').map(f => f.depart.padStart(5, '0')))]
      .filter(t => !today || Number(t.slice(0, 2)) * 60 + Number(t.slice(3)) > vnMinutes)
      .sort();
    if (times.length) return { date: day.date, times: times.join(', '), today };
  }
  return null;
}

/**
 * @param {{group:string,key:string,change?:string,unconfirmed?:string}|null} notified  tin đã báo gần nhất;
 *   change: lần đổi lịch đã báo; unconfirmed: ngày đã báo có lịch tàu mà cảng chưa xác nhận
 * @param {object} next  lịch tàu mới
 * @param {string} todayIso
 * @param {number} vnHour  giờ Việt Nam hiện tại (0–23)
 * @param {number} [vnMinute]  phút hiện tại, để không nêu chuyến đã chạy
 * @returns {{alert:{title:string,body:string,title_en:string,body_en:string,kind:string}|null, notified:object|null}}
 *   notified: trạng thái cần ghi lại (sau khi gửi xong, nếu có alert).
 */
function decideAlert(notified, next, todayIso, vnHour, vnMinute = 0) {
  const main = decideRunning(notified, next, todayIso, vnHour, vnMinute);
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
      title: c.summary.replace(/^Cảng đổi/, 'Đổi').replace(/\/\d{4}/g, ''),
      body: `${c.detail} Cần kiểm tra lại với cảng Sa Kỳ.`,
      title_en: summaryEn(c).replace(/ \d{4}\b/g, ''),
      body_en: `${c.detail_en} Please check with Sa Kỳ port.`,
    },
  };
}

/** Tin tàu ngừng, sắp chạy lại hoặc đã chạy lại. */
function decideRunning(notified, next, todayIso, vnHour, vnMinute) {
  const s = stateOf(next, todayIso);
  const keep = { alert: null, notified };
  const resume = next.port_resume;
  const confirmed = !!resume && !resume.expected && (!resume.from || resume.from <= todayIso);
  // Sáng nay mới báo "có lịch tàu": cảng ra thông báo chạy lại thì báo thêm một tin.
  const nowConfirmed = confirmed && s.key === 'ok' && !!notified && notified.unconfirmed === todayIso;
  if (!s.key || (notified && notified.key === s.key && !nowConfirmed)) return keep;
  const mark = { group: s.group, key: s.key, ...(notified && notified.change ? { change: notified.change } : {}) };
  const check = ' Cần kiểm tra lại với cảng Sa Kỳ.';
  const checkEn = ' Please check with Sa Kỳ port.';

  if (s.kind === 'ban') {
    const ban = next.port_ban;
    const startsLater = next.sea_status.level !== 'suspended';
    const [vi, en] = banText(ban);
    return {
      notified: mark,
      alert: {
        kind: 'ban',
        title: startsLater ? 'Tàu sắp ngừng chạy' : 'Không xuất tàu',
        body: `${vi}${check}`,
        title_en: startsLater ? 'Ferries will stop soon' : 'No ferries',
        body_en: `${en}${checkEn}`,
      },
    };
  }

  if (s.kind === 'no_trips') {
    if (next.unread_since) return keep;
    // Đã báo ngừng rồi thì "không có chuyến" không phải tin mới.
    if (!notified || notified.key !== 'ok') return keep;
    return {
      notified: mark,
      alert: {
        kind: 'no_trips',
        title: 'Chưa thấy chuyến tàu nào',
        body: `Tàu có thể đang tạm dừng.${check}`,
        title_en: 'No ferries listed',
        body_en: `Ferries may be suspended.${checkEn}`,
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
          ? 'Tàu sắp chạy lại'
          : from
            ? `Dự kiến có tàu ngày ${dm(from)}`
            : 'Tàu dự kiến chạy lại',
        body: `${expected ? 'Đây mới là dự kiến.' : from ? `Từ ngày ${dm(from)}.` : 'Theo thông báo của cảng.'}${check}`,
        title_en: !expected
          ? 'Ferries will run again soon'
          : from
            ? `Ferries expected on ${dmEn(from)}`
            : 'Ferries expected to run again',
        body_en: `${expected ? 'This is only a forecast.' : from ? `From ${dmEn(from)}.` : 'Announced by the port.'}${checkEn}`,
      },
    };
  }

  // Hôm nay có chuyến trở lại.
  if (!notified) return { alert: null, notified: mark };
  // Trang cảng chưa cho đọc lịch: lịch đang có là bản cũ, không đủ để báo tàu chạy lại.
  if (!confirmed && next.unread_since) return keep;
  // Mới chỉ thấy lịch chuyến (hoặc "dự kiến"): sáng sớm cảng vẫn có thể cấm tàu.
  if (!confirmed && vnHour < MORNING_NOTICE_HOUR) return keep;
  const trips = nextTrips(next, todayIso, vnHour * 60 + vnMinute);
  // Nêu ngày khi chuyến gần nhất không phải hôm nay.
  const list = trips ? `Sa Kỳ → Lý Sơn ${trips.today ? 'hôm nay' : `ngày ${dm(trips.date)}`}: ${trips.times}.` : '';
  const listEn = trips ? `Sa Kỳ → Lý Sơn ${trips.today ? 'today' : `on ${dmEn(trips.date)}`}: ${trips.times}.` : '';
  if (!confirmed && notified.key === 'no_trips') {
    // Cảng không hề báo ngừng, chỉ là trang cảng có lúc không hiện lịch: nói rõ để khách khỏi lo.
    return {
      notified: mark,
      alert: {
        kind: 'resume',
        title: 'Trang cảng đã có lịch tàu',
        body: `${list ? `${list} ` : ''}Trước đó trang cảng không hiện chuyến nào.${check}`,
        title_en: 'Ferry times are listed again',
        body_en: `${listEn ? `${listEn} ` : ''}Earlier the port website listed no ferries.${checkEn}`,
      },
    };
  }
  if (!confirmed) {
    const later = !!trips && !trips.today;
    return {
      notified: { ...mark, unconfirmed: todayIso },
      alert: {
        kind: 'resume',
        title: later ? `Có lịch tàu ngày ${dm(trips.date)}` : 'Hôm nay có lịch tàu',
        body: `${trips ? `Sa Kỳ → Lý Sơn: ${trips.times}. ` : ''}Cảng chưa xác nhận chạy lại.${check}`,
        title_en: later ? `Ferries listed for ${dmEn(trips.date)}` : 'Ferries listed for today',
        body_en: `${trips ? `Sa Kỳ → Lý Sơn: ${trips.times}. ` : ''}Not yet confirmed by the port.${checkEn}`,
      },
    };
  }
  return {
    notified: mark,
    alert: {
      kind: 'resume',
      title: 'Tàu đã chạy lại',
      body: `${list || 'Cảng đã có chuyến trở lại.'}${check}`,
      title_en: 'Ferries are running again',
      body_en: `${listEn || 'The port lists ferries again.'}${checkEn}`,
    },
  };
}

module.exports = { decideAlert, stateOf, MORNING_NOTICE_HOUR };
