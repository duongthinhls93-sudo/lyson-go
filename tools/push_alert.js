// Quyết định có gửi thông báo đẩy hay không, dựa trên lịch tàu cũ và mới.
// Chỉ gửi khi trạng thái THAY ĐỔI, để người dùng không bị báo lặp lại:
// - Cảng đăng thông báo cấm tàu mới (hoặc đổi ngày cấm).
// - Trang cảng hết sạch chuyến tàu (khi không đọc được thông báo).
// - Tàu chạy lại sau khi bị cấm/hết chuyến.

/** Trạng thái rút gọn của một bản lịch tàu. */
function stateOf(schedule) {
  if (!schedule || !schedule.sea_status) return { kind: 'unknown', key: 'unknown' };
  const ban = schedule.port_ban;
  if (ban && ban.kind === 'ban') {
    return { kind: 'ban', key: ['ban', ban.image || '', ban.from || '', ban.until || ''].join('|') };
  }
  const level = schedule.sea_status.level;
  if (level === 'suspended') return { kind: 'no_trips', key: 'no_trips' };
  if (level === 'ok') return { kind: 'ok', key: 'ok' };
  return { kind: 'other', key: 'other' };
}

function todayTrips(schedule, todayIso) {
  const day = (schedule.days || []).find(d => d.date === todayIso);
  if (!day || day.suspended) return '';
  const times = [...new Set(day.ferries.filter(f => f.from === 'Sa Kỳ').map(f => f.depart))].sort();
  return times.length ? `Sa Kỳ → Lý Sơn hôm nay: ${times.join(', ')}.` : '';
}

/**
 * @returns {{title:string, body:string, kind:string}|null}
 */
function decideAlert(prev, next, todayIso) {
  const a = stateOf(prev);
  const b = stateOf(next);
  if (a.key === b.key || b.kind === 'unknown') return null;
  const check = ' Cần kiểm tra lại với cảng Sa Kỳ.';

  if (b.kind === 'ban') {
    const ban = next.port_ban;
    const startsLater = next.sea_status.level !== 'suspended';
    return {
      kind: 'ban',
      title: startsLater ? 'Tàu Sa Kỳ – Lý Sơn sắp ngừng chạy' : 'Tàu Sa Kỳ – Lý Sơn: không xuất tàu',
      body: `${ban.summary}.${check}`,
    };
  }
  if (b.kind === 'no_trips' && a.kind === 'ok') {
    return {
      kind: 'no_trips',
      title: 'Trang cảng không có chuyến tàu nào',
      body: `Tàu Sa Kỳ – Lý Sơn có thể đang tạm dừng.${check}`,
    };
  }
  if (b.kind === 'ok' && (a.kind === 'ban' || a.kind === 'no_trips')) {
    const trips = todayTrips(next, todayIso);
    return {
      kind: 'resume',
      title: 'Tàu Sa Kỳ – Lý Sơn chạy lại',
      body: `Trang cảng đã có chuyến tàu trở lại.${trips ? ' ' + trips : ''}${check}`,
    };
  }
  return null;
}

module.exports = { decideAlert, stateOf };
