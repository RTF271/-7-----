// ==== РАСПИСАНИЕ ====
const SCHEDULE = {
  1: [ // Понедельник
    { name: "труд", room: "310", start: "14:15", end: "14:50" },
    { name: "физика", room: "310", start: "15:00", end: "15:35" },
    { name: "география", room: "310", start: "15:45", end: "16:20" },
    { name: "история", room: "310", start: "16:30", end: "17:05" },
    { name: "алгебра", room: "310", start: "17:10", end: "17:45" },
    { name: "литература", room: "310", start: "17:50", end: "18:25" },
  ],
  2: [ // Вторник
    { name: "Химия", room: "310", start: "13:30", end: "14:10" },
    { name: "музыка", room: "310", start: "14:20", end: "15:00" },
    { name: "английский", room: "310", start: "15:10", end: "15:50" },
    { name: "информатика", room: "310", start: "16:00", end: "16:40" },
    { name: "история", room: "310", start: "16:45", end: "17:25" },
    { name: "алгебра", room: "310", start: "17:30", end: "18:10" },
    { name: "биология", room: "310", start: "18:15", end: "18:55" },
  ],
  3: [ // Среда
    { name: "физика", room: "310", start: "13:30", end: "14:10" },
    { name: "обзр", room: "310", start: "14:20", end: "15:00" },
    { name: "история", room: "310", start: "15:10", end: "15:50" },
    { name: "алгебра", room: "310", start: "16:00", end: "16:40" },
    { name: "русский язык", room: "310", start: "16:45", end: "17:25" },
    { name: "физ-ра", room: "спорт зал", start: "17:30", end: "18:10" },
    { name: "геометрия", room: "310", start: "18:15", end: "18:55" },
  ],
  4: [ // Четверг
    { name: "физ-ра", room: "спорт зал", start: "13:30", end: "14:10" },
    { name: "английский язык", room: "310", start: "14:20", end: "15:00" },
    { name: "Русский язык", room: "310", start: "15:10", end: "15:50" },
    { name: "география", room: "310", start: "16:00", end: "16:40" },
    { name: "литература", room: "310", start: "16:45", end: "17:25" },
    { name: "биология", room: "310", start: "17:30", end: "18:10" },
  ],
  5: [ // Пятница
    { name: "английский язык", room: "212", start: "13:30", end: "14:10" },
    { name: "Химия", room: "308", start: "14:20", end: "15:00" },
    { name: "русский язык", room: "310", start: "15:10", end: "15:50" },
    { name: "физ-ра", room: "спорт зал", start: "16:00", end: "16:40" },
    { name: "геометрия", room: "310", start: "16:45", end: "17:25" },
    { name: "вероятность", room: "310", start: "17:30", end: "18:10" },
    { name: "Личность", room: "310", start: "18:15", end: "18:55" },
  ],
  6: [], // Суббота
  7: [], // Воскресенье
};

// ==== ЛОГИКА ====
const now = new Date();
let dayOfWeek = now.getDay();
if (dayOfWeek === 0) dayOfWeek = 7;
const daySchedule = SCHEDULE[dayOfWeek] || [];

function toMinutes(str) {
  const [h, m] = str.split(":").map(Number);
  return h * 60 + m;
}
function nowMinutes() {
  return now.getHours() * 60 + now.getMinutes();
}
function fmtMinutes(totalMin) {
  const min = Math.max(0, Math.round(totalMin));
  if (min >= 60) {
    const h = Math.floor(min / 60);
    const m = min % 60;
    return `${h} ч ${m} мин`;
  }
  return `${min} мин`;
}

const curMin = nowMinutes();

let current = null;
let next = null;
let currentIndex = -1;

for (let i = 0; i < daySchedule.length; i++) {
  const l = daySchedule[i];
  const s = toMinutes(l.start);
  const e = toMinutes(l.end);
  if (curMin >= s && curMin < e) {
    current = l;
    currentIndex = i;
  }
  if (curMin < s && !next) {
    next = l;
  }
}

// Перемена?
let isBreak = false;
if (!current && next) {
  const nextIdx = daySchedule.indexOf(next);
  if (nextIdx > 0) {
    const prevEnd = toMinutes(daySchedule[nextIdx - 1].end);
    if (curMin >= prevEnd && curMin < toMinutes(next.start)) {
      isBreak = true;
    }
  }
}

// ==== ВИДЖЕТ ====
const widget = new ListWidget();
widget.backgroundColor = new Color("#0f1420");
widget.setPadding(14, 16, 14, 16);
widget.refreshAfterDate = new Date(Date.now() + 60 * 1000);

const accent = new Color("#4da3ff");
const muted = new Color("#8a93a6");
const green = new Color("#4ade80");
const red = new Color("#f87171");

function addLine(text, opts = {}) {
  const t = widget.addText(text);
  t.font = opts.font || Font.systemFont(13);
  t.textColor = opts.color || Color.white();
  t.minimumScaleFactor = 0.7;
  t.lineLimit = opts.lineLimit || 1;
  return t;
}

// Заголовок
const header = widget.addStack();
header.layoutHorizontally();
const dateText = header.addText(
  now.toLocaleDateString("ru-RU", { weekday: "long", day: "numeric", month: "short" })
);
dateText.font = Font.systemFont(12, FontWeight.medium);
dateText.textColor = muted;
header.addSpacer();
if (current) {
  const badge = header.addText("СЕЙЧАС");
  badge.font = Font.systemFont(10, FontWeight.bold);
  badge.textColor = green;
} else if (isBreak) {
  const badge = header.addText("ПЕРЕМЕНА");
  badge.font = Font.systemFont(10, FontWeight.bold);
  badge.textColor = accent;
}
widget.addSpacer(6);

if (current) {
  addLine(current.name, { font: Font.boldSystemFont(18), lineLimit: 1 });
  addLine(`каб. ${current.room} · урок ${currentIndex + 1} из ${daySchedule.length}`, {
    font: Font.systemFont(12),
    color: accent,
  });
  widget.addSpacer(4);

  const startMin = toMinutes(current.start);
  const endMin = toMinutes(current.end);
  const ratio = Math.min(1, Math.max(0, (curMin - startMin) / (endMin - startMin)));
  addLine(`${Math.round(ratio * 100)}% · осталось ${fmtMinutes(endMin - curMin)}`, {
    font: Font.systemFont(11),
    color: muted,
  });
  widget.addSpacer(6);

  addLine("──────────", { font: Font.systemFont(10), color: new Color("#2a3244") });
  widget.addSpacer(2);

  if (next) {
    addLine(`Далее: ${next.name}`, { font: Font.systemFont(13, FontWeight.medium), lineLimit: 1 });
    addLine(`каб. ${next.room} · ${next.start}`, { font: Font.systemFont(12), color: accent });
  } else {
    addLine("Следующих уроков нет", { font: Font.systemFont(12), color: muted });
  }
  widget.addSpacer(4);

  const bellLine = widget.addStack();
  bellLine.layoutHorizontally();
  const l = bellLine.addText("Звонок через ");
  l.font = Font.systemFont(12);
  l.textColor = muted;
  const minsLeft = endMin - curMin;
  const r = bellLine.addText(fmtMinutes(minsLeft));
  r.font = Font.systemFont(12, FontWeight.semibold);
  r.textColor = minsLeft <= 5 ? red : Color.white();
} else if (next) {
  if (isBreak) {
    addLine("🔔 Перемена", { font: Font.boldSystemFont(16), color: accent });
    widget.addSpacer(2);
    addLine(`Далее: ${next.name}`, { font: Font.systemFont(13, FontWeight.medium), lineLimit: 1 });
    addLine(`каб. ${next.room} · ${next.start}`, { font: Font.systemFont(12), color: muted });
  } else {
    addLine("Следующий урок:", { font: Font.systemFont(11), color: muted });
    addLine(next.name, { font: Font.boldSystemFont(18), lineLimit: 1 });
    addLine(`каб. ${next.room}`, { font: Font.systemFont(13), color: accent });
    widget.addSpacer(6);
    const startMin = toMinutes(next.start);
    const minsUntil = startMin - curMin;
    const stack = widget.addStack();
    stack.layoutHorizontally();
    const a = stack.addText("До начала через ");
    a.font = Font.systemFont(12);
    a.textColor = muted;
    const b = stack.addText(fmtMinutes(minsUntil));
    b.font = Font.systemFont(13, FontWeight.semibold);
    b.textColor = Color.white();
    widget.addSpacer(4);
    addLine(`${next.start} – ${next.end}`, { font: Font.systemFont(12), color: muted });
  }
} else {
  addLine("Уроки закончились 🎉", { font: Font.boldSystemFont(16) });
  addLine("Хорошего отдыха!", { font: Font.systemFont(12), color: muted });
}

if (config.runsInWidget) {
  Script.setWidget(widget);
} else {
  await widget.presentMedium();
}
Script.complete();