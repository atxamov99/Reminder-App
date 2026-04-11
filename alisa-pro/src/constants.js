export const CATS = [
  { id: 'umumiy', dot: '#60a5fa', emoji: '📋' },
  { id: 'ish', dot: '#a78bfa', emoji: '💼' },
  { id: 'shaxsiy', dot: '#34d399', emoji: '🏠' },
  { id: 'muhim', dot: '#f87171', emoji: '⚡' },
]

export const THEMES = ['dark', 'light', 'aurora', 'rose']
export const THEME_DOTS = ['#6d5aff', '#f4f4f8', '#38bdf8', '#f472b6']
export const FID = ['all', 'active', 'done', 'reminder', 'pinned', 'priority']
export const REPEAT_IDS = ['none', 'daily', 'weekly', 'monthly']
export const PRIORITIES = ['high', 'med', 'low']

export const T = {
  uz: {
    pages: ['Asosiy', 'Eslatmalar', 'Kalendar', 'Dashboard', 'Focus'],
    title: 'Alisa Pro', addBtn: "Qo'shish",
    searchPh: 'Qidirish...',
    filters: ['Barchasi', 'Faol', 'Bajarildi', 'Eslatmali', 'Muhim(Pin)', 'Yuqori'],
    cats: ['Umumiy', 'Ish', 'Shaxsiy', 'Muhim'],
    empty: "Eslatmalar yo'q", emptyS: 'Hech narsa topilmadi',
    emptyAdd: "Birinchi eslatmani qo'shing",
    mAdd: 'Yangi eslatma', mEdit: 'Tahrirlash',
    lTitle: 'Sarlavha', lBody: 'Matn', lCat: 'Kategoriya', lRem: 'Eslatma vaqti',
    lTags: 'Teglar', lRepeat: 'Takroriy', lPriority: 'Muhimlik',
    phTitle: 'Sarlavha...', phBody: "Qo'shimcha matn...", phTags: "Teg qo'sh, Enter bosing",
    errT: 'Sarlavha shart!', cancel: 'Bekor', save: 'Saqlash',
    confT: "O'chirishni tasdiqlang", confP: "Bu eslatma butunlay o'chiriladi.",
    no: 'Bekor', yes: "O'chirish",
    saved: 'Saqlandi ✓', added: "Qo'shildi ✓", deleted: "O'chirildi",
    pinned: "Muhim qilindi", unpinned: "Muhim olib tashlandi",
    markedDone: 'Bajarildi!', markedUndone: "Bajarilmagan qilindi",
    repeat: ["Yo'q", 'Har kun', 'Har hafta', 'Har oy'],
    priority: ['Yuqori', "O'rta", 'Past'],
    aName: 'Alisa', aIdle: 'Eslatmalarni kuzatmoqda...', aSpeak: 'Gapirmoqda...',
    aWelcome: "Assalomu alaykum! Men Alisa Pro. Eslatmalaringizni vaqtida aytib beraman.",
    aRemind: (t) => `Eslatma: ${t}`,
    speakNote: "O'qib ber", muteOn: "Ovoz o'chiq", muteOff: "Ovoz yoq",
    micStart: "Gapiring...", micStop: "Tinglamoqda...",
    sTitle: 'Sozlamalar', s1: 'Alisa — Ovoz', s2: 'Ilova', s3: "Ma'lumotlar", s4: 'Xavfli zona',
    sPitch: 'Ovoz toni', sRate: 'Tezlik', sVol: "Balandlik", sVoice: 'Ovoz', sAuto: 'Avtomatik',
    sGreet: 'Salomlash', sMute: "Ovozni o'chirish", sTest: "Sinab ko'rish",
    sTheme: 'Mavzu', sLang: 'Til', sNotif: 'Push-bildirishnomalar', sNotifReq: "Ruxsat so'rash",
    sExp: 'JSON export', sImp: 'JSON import',
    sClear: "Hammasini o'chirish", sClearQ: "Barcha ma'lumotlar o'chiriladi. Davom etasizmi?",
    sReset: 'Sozlamalarni tiklash',
    slow: 'Sekin', normal: 'Normal', fast: 'Tez', low: 'Past', high: 'Baland',
    themes: ["Qorong'u", "Yorug'", 'Aurora', 'Atirgul'],
    dTotal: "Jami", dDone: 'Bajarildi', dActive: "Faol", dOverdue: "Muddati o'tgan",
    dCatDist: 'Kategoriyalar', dWeekly: "Haftalik faollik", dActivity: 'Faollik',
    calMonths: ['Yanvar','Fevral','Mart','Aprel','May','Iyun','Iyul','Avgust','Sentabr','Oktabr','Noyabr','Dekabr'],
    calDays: ['Du','Se','Ch','Pa','Ju','Sh','Ya'],
    focusTitle: 'Focus Rejimi', focusSub: "Chalg'itmasdan ishlash",
    streakTitle: 'Streak', streakSub: 'kun ketma-ket',
    quickAdd: "Tez qo'shish...",
    aiSuggest: '🤖 AI tavsiya',
    aiMsg: "Bugun 3 ta muddati o'tgan eslatma bor. Ularni ko'rib chiqasizmi?",
    aiAction: "Ko'rish", aiDismiss: "Yoping",
    quickComplete: 'Bajarish', quickPin: 'Pin',
  }
}

export function ls(k) { try { return localStorage.getItem(k) } catch { return null } }
export function lsj(k) { try { return JSON.parse(localStorage.getItem(k)) } catch { return null } }
export function ss(k, v) { try { localStorage.setItem(k, v) } catch {} }
export function ssj(k, v) { try { localStorage.setItem(k, JSON.stringify(v)) } catch {} }
export function isOv(dt) { return dt && new Date(dt) < new Date() }
export function fmtD(ts) { return new Date(ts).toLocaleDateString('uz-UZ', { day: 'numeric', month: 'short', year: 'numeric' }) }
export function fmtDT(dt) {
  const d = new Date(dt)
  return d.toLocaleDateString('uz-UZ', { day: 'numeric', month: 'short' }) + ' ' + d.toLocaleTimeString('uz-UZ', { hour: '2-digit', minute: '2-digit' })
}
