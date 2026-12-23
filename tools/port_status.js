// Từ lịch chuyến + thông báo của cảng, suy ra trạng thái tàu cho app.
// Hàm thuần (không gọi mạng) để kiểm tra được bằng test.
const { analyzeNotice, banCovers, decideBan, isUnclear, fmt, fmtEn, summaryEn } = require('./port_notice');

/**
 * @param {object} o
 * @param {{date:string, display:string, ferries:object[]}[]} o.days
 * @param {{image:string, text:string|null}[]} o.notices  text null = chưa đọc được ảnh
 * @param {object} o.previous  ferries.json lần trước
 * @param {string} o.todayIso
 * @param {string} o.now  thời điểm lấy lịch (ISO)
 */
function buildStatus({ days, notices: raw, previous, todayIso, now }) {
  const notices = raw.map(n => {
    if (n.text == null) return { ...n, kind: 'unread' };
    const read = analyzeNotice(n.text, todayIso);
    return { ...n, ...read, ...(isUnclear(n.text, read, todayIso) ? { kind: 'unclear' } : {}) };
  });
  const unclear = notices.find(n => n.kind === 'unread' || n.kind === 'unclear');
  const today = days.find(d => d.date === todayIso);
  const hasTripsToday = !!today && today.ferries.length > 0;
  const total = days.reduce((s, d) => s + d.ferries.length, 0);

  const prevBan = previous.port_ban && previous.port_ban.kind === 'ban' ? previous.port_ban : null;
  const { ban, resume, source } = decideBan({
    shownBan: notices.find(n => n.kind === 'ban'),
    shownResume: notices.find(n => n.kind === 'resume'),
    hasUnread: !!unclear,
    prevBan,
    hasTripsToday,
    todayIso,
    now,
  });

  // Cảng hẹn ngày chạy lại ở tương lai: từ nay tới ngày đó vẫn chưa có tàu.
  const waiting = !!resume && !!resume.from && resume.from > todayIso && !hasTripsToday;

  const outDays = days.map(d => {
    if (banCovers(ban, d.date, todayIso)) {
      return { ...d, suspended: true, note: 'Không xuất tàu theo thông báo của cảng Sa Kỳ', note_en: 'Sa Kỳ port says ferries are not running' };
    }
    if (waiting && d.date < resume.from) {
      return { ...d, suspended: true, note: `${resume.summary}`, note_en: summaryEn(resume) };
    }
    return d;
  });

  const noticeImage = (ban && ban.image) || (resume && resume.image) || (raw[0] && raw[0].image) || null;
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
      detail: `${resume.summary}. Cần kiểm tra lại với cảng Sa Kỳ trước khi đi.` + noticeNote,
      resume_estimate: `${resume.expected ? 'Ngày' : 'Từ ngày'} ${fmt(resume.from)}`,
      message_en: 'No ferries today',
      detail_en: `${summaryEn(resume)}. ${checkEn}`,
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
  } else if (total === 0) {
    // Trang cảng tải bình thường nhưng không có chuyến nào trong 3 ngày.
    seaStatus = {
      ...base,
      level: 'suspended',
      message: 'Trang cảng không có chuyến tàu nào',
      detail:
        `Trang cangsaky.com.vn không đăng chuyến tàu nào từ ${days[0].display} đến ${days[days.length - 1].display}. Tàu có thể đang tạm dừng. Cần kiểm tra lại với cảng Sa Kỳ.` +
        noticeNote,
      message_en: 'The port lists no ferries',
      detail_en: `The port website lists no ferries from ${fmtEn(days[0].date)} to ${fmtEn(days[days.length - 1].date)}. Service may be suspended. ${checkEn}`,
    };
  } else {
    seaStatus = {
      ...base,
      level: 'warning',
      message: 'Hôm nay trang cảng chưa có chuyến tàu',
      detail: 'Có thể tàu tạm dừng hoặc cảng chưa đăng lịch. Cần kiểm tra lại với cảng Sa Kỳ.' + noticeNote,
      message_en: 'No ferries listed for today',
      detail_en: `Ferries may be suspended, or the port has not posted times yet. ${checkEn}`,
    };
  }

  return {
    sea_status: seaStatus,
    port_ban: ban,
    port_resume: resume,
    port_notices: notices.map(({ image, text, kind, ocr }) => ({ image, text, kind, ocr })),
    days: outDays,
    banSource: source,
  };
}

module.exports = { buildStatus };
