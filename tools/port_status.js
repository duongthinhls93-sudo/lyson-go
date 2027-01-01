// Từ lịch chuyến + thông báo của cảng, suy ra trạng thái tàu cho app.
// Hàm thuần (không gọi mạng) để kiểm tra được bằng test.
const {
  analyzeNotice, banCovers, changeActive, changedTrips, decideBan, isUnclear, fmt, fmtEn, summaryEn,
} = require('./port_notice');

/**
 * Nội dung tin đổi lịch: "Do thời tiết, ngày 25/12 có 2 chuyến: 08:00 Lý Sơn → Sa Kỳ, ...".
 * Chỉ nêu giờ khi lịch trên trang cảng khớp với ảnh thông báo.
 */
function changeDetail(change, days) {
  const lists = days
    .filter(d => change.from && d.date >= change.from && d.date <= (change.until || change.from))
    .map(d => ({ date: d.date, trips: changedTrips(change, d) }))
    .filter(x => x.trips);
  if (!lists.length) {
    return {
      detail: `${change.weather ? 'Do thời tiết, c' : 'C'}ảng Sa Kỳ điều chỉnh lịch tàu. Hãy xem ảnh thông báo để biết giờ mới.`,
      detail_en: `Sa Kỳ port has changed the ferry times${change.weather ? ' because of the weather' : ''}. See the port notice for the new times.`,
    };
  }
  const list = trips => trips.map(f => `${f.depart} ${f.from} → ${f.to}`).join(', ');
  const vi = lists.map(l => `ngày ${fmt(l.date).slice(0, 5)} có ${l.trips.length} chuyến: ${list(l.trips)}`).join('. ');
  const en = lists.map(l => `${l.trips.length} ${l.trips.length === 1 ? 'ferry' : 'ferries'} on ${fmtEn(l.date).slice(0, -5)}: ${list(l.trips)}`).join('. ');
  return {
    detail: change.weather ? `Do thời tiết, ${vi}.` : `N${vi.slice(1)}.`,
    detail_en: change.weather ? `Because of the weather, ${en}.` : `${en}.`,
  };
}

/**
 * @param {object} o
 * @param {{date:string, display:string, ferries:object[]}[]} o.days
 * @param {{image:string, text:string|null}[]} o.notices  text null = chưa đọc được ảnh
 * @param {object} o.previous  ferries.json lần trước
 * @param {string} o.todayIso
 * @param {string} o.now  thời điểm lấy lịch (ISO)
 * @param {boolean} [o.unread]  lần này không đọc được lịch, days là bản cũ
 */
function buildStatus({ days, notices: raw, previous, todayIso, now, unread = false }) {
  const notices = raw.map(n => {
    if (n.text == null) return { ...n, kind: 'unread' };
    let read = analyzeNotice(n.text, todayIso);
    if (read.partial) {
      // Ảnh ghi vừa bỏ chuyến vừa còn chuyến: lịch trên trang cảng có đúng số chuyến đó thì là đổi lịch.
      const { partial, ...ban } = read;
      read = changedTrips(partial, days.find(d => d.date === partial.from)) ? partial : ban;
    }
    return { ...n, ...read, ...(isUnclear(n.text, read, todayIso) ? { kind: 'unclear' } : {}) };
  });
  const unclear = notices.find(n => n.kind === 'unread' || n.kind === 'unclear');
  const today = days.find(d => d.date === todayIso);
  const hasTripsToday = !!today && today.ferries.length > 0;
  const total = days.reduce((s, d) => s + d.ferries.length, 0);

  const prevBan = previous.port_ban && previous.port_ban.kind === 'ban' ? previous.port_ban : null;
  const shownBan = notices.find(n => n.kind === 'ban');
  const read = notices
    .filter(n => changeActive(n, todayIso))
    .sort((a, b) => (a.from || '').localeCompare(b.from || ''))[0];
  const found = read ? { ...read, text: undefined, ...changeDetail(read, days) } : null;
  // Đang ngừng tàu mà cảng đăng lịch điều chỉnh cho một ngày: ngày đó tàu chạy lại.
  const stopped = !!shownBan || !!prevBan || (!!previous.sea_status && previous.sea_status.level === 'suspended');
  const back = found && found.from && stopped
    ? { ...found, kind: 'resume', expected: false, summary: `Cảng Sa Kỳ thông báo có tàu trở lại từ ngày ${fmt(found.from)}, theo lịch điều chỉnh` }
    : null;
  const { ban, resume, source } = decideBan({
    shownBan,
    shownResume: notices.find(n => n.kind === 'resume') || back,
    hasUnread: !!unclear,
    prevBan,
    // Lịch cũ không đủ để tin là đã hết cấm tàu.
    hasTripsToday: hasTripsToday && !unread,
    todayIso,
    now,
  });

  // Ngày đổi lịch mà cũng bị cấm tàu thì lệnh cấm thắng.
  const change = found && !(ban && banCovers(ban, found.from || todayIso, todayIso)) ? found : null;

  // Cảng hẹn ngày chạy lại ở tương lai: từ nay tới ngày đó vẫn chưa có tàu.
  const waiting = !!resume && !!resume.from && resume.from > todayIso && !hasTripsToday;

  const outDays = days.map(d => {
    // "Dự kiến có tàu ngày 24/12": từ ngày đó chưa chắc còn cấm. Có lịch thì vẫn đưa, app tự ghi "chưa chắc có tàu".
    const mayRun = !!ban && !ban.until && !!ban.expectedDate && d.date > todayIso && d.date >= ban.expectedDate;
    if (!mayRun && banCovers(ban, d.date, todayIso)) {
      return { ...d, suspended: true, note: 'Không xuất tàu theo thông báo của cảng Sa Kỳ', note_en: 'Sa Kỳ port says ferries are not running' };
    }
    if (waiting && d.date < resume.from) {
      return { ...d, suspended: true, note: `${resume.summary}`, note_en: summaryEn(resume) };
    }
    return d;
  });

  const noticeImage =
    (ban && ban.image) || (resume && resume.image) || (change && change.image) || (raw[0] && raw[0].image) || null;
  const noticeNote = noticeImage ? ' Bấm "Xem thông báo của cảng Sa Kỳ" để xem bản gốc.' : '';
  const base = { updated_at: now, suspended_until: null, resume_estimate: null, notice_image: noticeImage };

  const checkEn = 'Please check with Sa Kỳ port before you travel.';

  let seaStatus;
  if (ban && banCovers(ban, todayIso, todayIso)) {
    seaStatus = {
      ...base,
      level: 'suspended',
      message: 'Cảng thông báo không xuất tàu',
      detail:
        `${ban.summary}.` +
        (source === 'remembered' ? ' Cảng chưa đăng thông báo chạy lại.' : '') +
        ' Cần kiểm tra lại với cảng Sa Kỳ trước khi đi.' +
        noticeNote,
      suspended_until: ban.until || null,
      resume_estimate: ban.until
        ? `Sau ngày ${fmt(ban.until)}`
        : ban.expectedDate
          ? `Ngày ${fmt(ban.expectedDate)}`
          : ban.untilFurtherNotice
            ? 'Khi cảng có thông báo mới'
            : null,
      message_en: 'Ferries are not running',
      detail_en: `${summaryEn(ban)}.` + (source === 'remembered' ? ' The port has not posted a restart notice yet.' : '') + ` ${checkEn}`,
      resume_estimate_en: ban.until
        ? `After ${fmtEn(ban.until)}`
        : ban.expectedDate
          ? fmtEn(ban.expectedDate)
          : ban.untilFurtherNotice
            ? 'When the port posts a new notice'
            : null,
    };
  } else if (ban) {
    seaStatus = {
      ...base,
      level: 'warning',
      message: `Cảng thông báo không xuất tàu từ ${fmt(ban.from)}`,
      detail: `${ban.summary}. Cần kiểm tra lại với cảng Sa Kỳ.` + noticeNote,
      suspended_until: ban.until || null,
      message_en: `Ferries will not run from ${fmtEn(ban.from)}`,
      detail_en: `${summaryEn(ban)}. ${checkEn}`,
    };
  } else if (waiting) {
    seaStatus = {
      ...base,
      level: 'suspended',
      message: 'Hôm nay chưa xuất tàu',
      detail: `${resume.summary}. ${resume === back ? `${back.detail} ` : ''}Cần kiểm tra lại với cảng Sa Kỳ trước khi đi.` + noticeNote,
      resume_estimate: `${resume.expected ? 'Ngày' : 'Từ ngày'} ${fmt(resume.from)}`,
      message_en: 'No ferries today',
      detail_en: `${summaryEn(resume)}. ${resume === back ? `${back.detail_en} ` : ''}${checkEn}`,
      resume_estimate_en: `${resume.expected ? '' : 'From '}${fmtEn(resume.from)}`,
    };
  } else if (hasTripsToday && unclear && !resume) {
    // Lịch có chuyến nhưng thông báo có thể là lệnh ngừng tàu: để khách tự xem ảnh gốc.
    seaStatus = {
      ...base,
      level: 'warning',
      message: 'Cảng có thông báo, cần xem lại',
      detail: 'App chưa đọc được nội dung thông báo này. Hãy xem ảnh gốc và gọi cảng Sa Kỳ trước khi đi.' + noticeNote,
      notice_image: unclear.image,
      message_en: 'The port has posted a notice',
      detail_en: 'The app could not read this notice, and it may be about ferries stopping. Open the original and call Sa Kỳ port before you travel.',
    };
  } else if (hasTripsToday && change) {
    seaStatus = {
      ...base,
      level: 'warning',
      // push_alert.js cần biết: tàu vẫn chạy, chỉ đổi giờ.
      topic: 'change',
      message: change.summary,
      detail: `${change.detail} Cần kiểm tra lại với cảng Sa Kỳ trước khi đi.` + noticeNote,
      notice_image: change.image,
      message_en: summaryEn(change),
      detail_en: `${change.detail_en} ${checkEn}`,
    };
  } else if (hasTripsToday) {
    seaStatus = {
      ...base,
      level: 'ok',
      message: 'Tàu chạy theo lịch cảng Sa Kỳ',
      detail:
        (resume ? `${resume.summary}. ` : '') +
        'Lịch lấy tự động từ cangsaky.com.vn. Khi biển động, cần kiểm tra lại với cảng Sa Kỳ.' +
        noticeNote,
      message_en: 'Ferries are running to schedule',
      detail_en: (resume ? `${summaryEn(resume)}. ` : '') + `Times come from cangsaky.com.vn. ${checkEn}`,
    };
  } else {
    // Không thấy chuyến thì chỉ nói đúng như vậy. Tàu tạm dừng hay không là do cảng thông báo, app không đoán.
    const from = days[0], to = days[days.length - 1];
    seaStatus = {
      ...base,
      level: 'warning',
      message: total === 0 ? 'Trang cảng chưa đăng chuyến tàu nào' : 'Hôm nay trang cảng chưa đăng chuyến tàu',
      detail:
        (total === 0 ? `Trang cangsaky.com.vn chưa đăng chuyến nào từ ${from.display} đến ${to.display}. ` : '') +
        (unclear ? 'Cảng có thông báo mà app chưa đọc được. ' : 'App chưa thấy thông báo ngừng tàu của cảng. ') +
        'Cần kiểm tra lại với cảng Sa Kỳ.' +
        noticeNote,
      message_en: total === 0 ? 'The port has not listed any ferries' : 'No ferries listed for today yet',
      detail_en:
        (total === 0 ? `The port website lists no ferries from ${fmtEn(from.date)} to ${fmtEn(to.date)}. ` : '') +
        (unclear ? 'The port has posted a notice the app could not read. ' : 'The app has not seen a notice that ferries are stopping. ') +
        checkEn,
    };
  }

  // Còn tin quan trọng hơn thì tin đổi lịch ghi thêm bên dưới, không bỏ mất.
  if (change && !seaStatus.topic && !(resume && resume === back)) {
    seaStatus.detail = `${change.summary}. ${change.detail} ${seaStatus.detail}`;
    seaStatus.detail_en = `${summaryEn(change)}. ${change.detail_en} ${seaStatus.detail_en}`;
  }

  return {
    sea_status: seaStatus,
    port_ban: ban,
    port_resume: resume,
    port_change: change,
    port_notices: notices.map(({ image, text, kind, ocr }) => ({ image, text, kind, ocr })),
    days: outDays,
    banSource: source,
  };
}

/**
 * Trang cảng trả lời gì khi hỏi lịch một ngày: 'trips' có chuyến, 'empty' nói rõ là chưa có chuyến,
 * 'blocked' là trả thứ khác. Từ 1/1/2027 trang cảng hay hỏi mã xác minh (captcha) thay cho lịch;
 * app từng tưởng đó là hết chuyến và báo nhầm. Gặp mã xác minh thì dừng, không tìm cách vượt qua.
 */
function readAnswer(body) {
  let data;
  try {
    data = JSON.parse(body).data;
  } catch {
    return 'blocked';
  }
  if (typeof data !== 'string') return 'blocked';
  if (data.includes('trip-card')) return 'trips';
  return /chưa có chuyến tàu/i.test(data) ? 'empty' : 'blocked';
}

/** Lịch đã đọc trước đó, từ hôm nay trở đi, bỏ các dấu ngừng tàu để tính lại. Rỗng nếu chưa từng đọc được hôm nay. */
function keptDays(previous, todayIso) {
  const days = (previous.days || [])
    .filter(d => d.date >= todayIso)
    .map(({ suspended, note, note_en, ...d }) => d);
  return days.some(d => d.date === todayIso) ? days : [];
}

/** Lịch vừa mất phải vắng liền chừng này mới tin. Trang cảng có lúc trả danh sách rỗng rồi lại có đủ chuyến. */
const EMPTY_MINUTES = 60;
const EMPTY_CHECKS = 3;

/** Những ngày lần trước còn chuyến mà lần này trang cảng trả danh sách rỗng. */
function emptiedDays(days, previous) {
  const had = (previous.days || []).filter(d => !d.suspended && d.ferries.length);
  return days.filter(d => !d.ferries.length && had.some(p => p.date === d.date));
}

/**
 * Trang cảng bỗng không hiện chuyến mà không đăng thông báo ngừng tàu: giữ lịch đã thấy gần nhất
 * tới khi vắng đủ lâu. Ngày 1/1/2027 app từng báo nhầm "Chưa thấy chuyến tàu nào" vì tin ngay lần đầu.
 * @param {object} status  kết quả buildStatus với lịch vừa đọc
 * @returns {{days: object[], empty: {since:string, checks:number}|null, held: boolean}}
 */
function holdEmptied({ days, status, previous, todayIso, now }) {
  const gone = emptiedDays(days, previous);
  // Cảng có nói ngừng tàu, hoặc hẹn ngày chạy lại: lịch rỗng là đúng.
  const explained = !!status.port_ban || (!!status.port_resume && status.port_resume.from > todayIso);
  if (!gone.length || explained) return { days, empty: null, held: false };
  const before = previous.empty;
  const empty = { since: (before && before.since) || now, checks: ((before && before.checks) || 0) + 1 };
  const minutes = (Date.parse(now) - Date.parse(empty.since)) / 60e3;
  if (empty.checks >= EMPTY_CHECKS && minutes >= EMPTY_MINUTES) return { days, empty: null, held: false };
  const kept = days.map(d => (gone.includes(d) ? previous.days.find(p => p.date === d.date) : d));
  return { days: kept, empty, held: true };
}

module.exports = { buildStatus, emptiedDays, holdEmptied, readAnswer, keptDays };
