/* Факультет математики ХГУ — общие данные через Supabase:
   вход, объявления кафедр, материалы, предметы и баллы, чат, админ-панель.
   Впишите сюда Project URL и anon (publishable) key из Supabase → Project Settings → API. */
(function () {
"use strict";
var CFG = {
  url: "https://daanwwkyefyzfipudjff.supabase.co",
  key: "sb_publishable_QXghfJ_DV4bAtWp-zhy3fA_yawuHVkv"
};
var DOMAIN = "mf.example.com"; // логин превращается в «логин@mf.example.com», почта не используется

var X = window.MFX;
if (!X) return;

/* ---------- тексты ---------- */
var S = {
ru: {
  ann: "Объявления", mat: "Материалы", chat: "Чат", login: "Войти", cab: "Кабинет", subj: "Мои предметы", admin: "Админ",
  noCfg: "Сервер ещё не подключён. Администратору сайта нужно вписать адрес Supabase в файл cloud.js.",
  needLogin: "Этот раздел доступен после входа.", pending: "Аккаунт ждёт подтверждения администратора. После подтверждения откроются материалы, чат и баллы.",
  noAccess: "Нет доступа к этому разделу.", loading: "Загрузка…", err: "Ошибка", saved: "Сохранено", empty: "Пока пусто",
  inT: "Вход", upT: "Регистрация", lg: "Логин", pw: "Пароль", pw2: "Пароль ещё раз", fio: "Фамилия Имя Отчество",
  inBtn: "Войти", upBtn: "Зарегистрироваться", out: "Выйти",
  lgHint: "Латинские буквы, цифры, точка, дефис; 3–30 символов.", pwShort: "Пароль — минимум 8 символов.", pwDiff: "Пароли не совпадают.",
  badLogin: "Неверный логин или пароль.", upOk: "Аккаунт создан. Дождитесь, пока администратор подтвердит его и назначит роль.",
  role: { pending: "ждёт подтверждения", student: "студент", teacher: "преподаватель", admin: "администратор" },
  dept: "Кафедра", grp: "Группа", faculty: "Весь факультет", all: "Все",
  annT: "Объявления кафедр", annSub: "Объявления на день от преподавателей. Каждая кафедра пишет свои.",
  annNew: "Новое объявление", annPh: "Текст объявления", annDay: "На дату", post: "Опубликовать", today: "Сегодня", del: "Удалить", delQ: "Удалить?",
  deptAnn: "Объявления кафедры",
  matT: "Материалы и программы", matSub: "Учебные материалы, программы, силлабусы и тесты кафедр.",
  kind: { material: "Материал", program: "Программа", syllabus: "Силлабус", test: "Тест" }, kindL: "Тип",
  title: "Название", file: "Файл", subject: "Предмет", noSubject: "— без предмета —", upload: "Загрузить", uploading: "Загрузка файла…",
  open: "Открыть", dl: "Скачать", allowDl: "Разрешить скачивание", denyDl: "Запретить скачивание",
  dlOn: "Скачивание разрешено", dlOff: "Только просмотр",
  noPreview: "Этот формат нельзя посмотреть в браузере. Загружайте материалы в PDF.",
  testsHint: "Тесты видят только администратор, автор и преподаватель предмета.", maxSize: "Файл больше 50 МБ.",
  subjT: "Мои предметы", subjSub: "Силлабус, студенты и баллы по вашим предметам.", pick: "— выберите —", noSubj: "Вам ещё не назначены предметы. Их назначает администратор.",
  syl: "Силлабус", save: "Сохранить", studs: "Студенты", addSt: "Добавить", grF: "Фильтр по группе",
  grades: "Баллы", wk: "+ Неделя", r1: "Рубеж 1", r2: "Рубеж 2", ex: "Экзамен", tot: "Итог", st: "Студент",
  grHint: "Дневные баллы 0–10 ставятся за каждый день занятий. Рубеж 1 — после 8 недель, рубеж 2 — после 16 недель, потом экзамен (0–100). Итог = среднее рубежей × 60% + экзамен × 40%. Баллы сохраняются сразу.",
  myGr: "Мои предметы и баллы", wkS: "Недельные",
  chatT: "Чат", gen: "Общий", newGrp: "Новая группа", grpName: "Название группы", members: "Участники", create: "Создать",
  rename: "Переименовать", delGrp: "Удалить группу", msgPh: "Сообщение…", send: "Отправить", edit: "Изменить", edited: "изм.",
  leave: "Выйти из группы", search: "Поиск",
  admT: "Администрирование", users: "Пользователи", subjects: "Предметы", teacher: "Преподаватель", addSubj: "Добавить предмет",
  newU: "Новые", roleL: "Роль",
  banned: "Доступ закрыт. Обратитесь к администратору.", offline: "Не удалось подключиться к серверу. Проверьте интернет и обновите страницу.",
  loginOnly: "Вход только для студентов и сотрудников факультета. Логин и пароль выдаёт администратор.",
  addStaff: "Добавить сотрудника", addStud: "Добавить студента", staff: "Сотрудники", students: "Студенты",
  pendingL: "Ожидают подтверждения", removed: "Удалённые", restore: "Вернуть", delUser: "Удалить",
  delUserQ: "Удалить «%»? Он больше не сможет войти. Баллы и сообщения сохранятся, вернуть доступ можно в разделе «Удалённые».",
  pwBtn: "Пароль", pwSetQ: "Новый пароль для «%» (минимум 8 символов):", pwOk: "Пароль изменён",
  newStaffT: "Новый сотрудник", newStudT: "Новый студент", genPw: "Придумать", created: "Аккаунт создан. Передайте данные для входа:",
  taken: "Такой логин уже занят.", copy: "Копировать", copied: "Скопировано", close: "Закрыть", findU: "Поиск по ФИО, логину или группе",
  perms: "Разрешения", permsSub: "Отметьте разделы, которые увидят студенты и преподаватели после входа. Администратор видит всё.",
  permStud: "Студент", permTch: "Преподаватель", section: "Раздел",
  sem: "Семестр", semStart: "Начало семестра", semHint: "Рубеж 1 — после 8 недель (с %1), рубеж 2 — после 16 недель (с %2), потом экзамен.",
  semNone: "Укажите дату начала семестра — тогда рубежи и экзамен откроются по срокам.",
  needSql: "Сначала запустите файл supabase-setup.sql в Supabase (SQL Editor → Run). Без него не работают разрешения, удаление пользователей и фото в чате.",
  day: "+ День", p1: "1–8 неделя", p2: "9–16 неделя", opensOn: "Откроется %", dayS: "Дневные",
  attach: "Фото или видео", voice: "Голосовое сообщение", rec: "Запись", cancel: "Отмена", sending: "Отправка…",
  noRec: "Этот браузер не умеет записывать голос.", noMic: "Нет доступа к микрофону. Разрешите его в настройках браузера.",
  needSql3: "Чтобы сохранять специальность, запустите в Supabase файл supabase-update-3.sql.",
  atS: { p: "✓", a: "Н", l: "О", e: "У" }, atL: { p: "был", a: "нб — не был", l: "опоздал", e: "уважительная причина" }, atT: "Посещаемость", atAll: "Все остальные были",
  atHint: "✓ — был, Н — не был, О — опоздал, У — уважительная причина. Нажмите ещё раз, чтобы снять отметку. Дневной балл сохраняется сразу.",
  pairS: "пара", ljBtn: "Журнал занятия", needSql7: "Запустите в Supabase файл supabase-update-7 (части 1–2).",
  myToday: "Мои пары сегодня", nowS: "сейчас", roomS: "ауд.", sunday: "Сегодня воскресенье — занятий нет.", noLessons: "Сегодня пар нет.",
  noSubjLesson: "Предмет группы % ещё не создан. Добавьте группу в «Админ» или нажмите там «🔄 Предметы».",
  exT: "Расписание сессии", exSub: "Экзамены и пересдачи групп. Студенты и преподаватели увидят их в кабинете.", exTeach: "Преподаватель / комиссия", exNote: "Примечание",
  exAdd: "Добавить", exNone: "Экзаменов пока нет.", exNeed: "Выберите группу, предмет и дату.", myExams: "Мои экзамены",
  dStud: "студентов с баллами", dAvg: "средний итог", dAbs: "Пропуски", dGroups: "По группам", dRisk: "Зона риска",
  dRiskSub: "Студенты с оценкой Fx или F или с 4 и больше пропусками по предмету.", dRiskNone: "Студентов в зоне риска нет.", rxSheet: "Ведомость пересдачи", sign: "Подпись",
  dTeach: "Преподаватели: последний ввод баллов", dTeachSub: "Красным — давно (больше 14 дней) или ни разу.", dLast: "Последний ввод", dNever: "ни разу",
  rxS: "Пересд.", rxHint: "Пересдача экзамена (для Fx и F). Заменяет экзамен в итоге.", abS: "Нб",
  tabPeople: "Люди", tabStudy: "Учёба", tabSettings: "Настройки", tabSched: "Расписание", tabStats: "Успеваемость",
  bkT: "Резервные копии", bkBtn: "Скачать всю базу", rsBtn: "Восстановить из копии", bkNever: "Резервной копии базы ещё нет. На бесплатном тарифе Supabase копий не делает — скачайте её сейчас.",
  bkOld: "Последняя резервная копия — %. Скачайте свежую: делайте это раз в неделю.", bkLast: "Последняя копия: %1 · строк: %2",
  bkHint: "Файл .json со всеми пользователями, предметами, баллами, посещаемостью и чатом. Храните его на компьютере или в облаке.",
  bkTable: "Сохраняю: %…", bkDone: "Копия скачана, строк: %.", rsBad: "Это не файл резервной копии сайта.",
  rsQ: "Восстановить из копии от %1? Будет добавлено и обновлено: %2. Ничего не удаляется.", rsPart: "Восстанавливаю: %…", rsDone: "Восстановлено.",
  stT: "Место для файлов", stUsed: "Занято %1 из 1 ГБ (%2%)", clOlder: "Удалить файлы чата старше", months: "мес.", clBtn: "Удалить",
  clNone: "Старых файлов нет.", clQ: "Удалить %1 файлов чата старше %2 мес.? Сообщения останутся, пропадут только фото, видео и голосовые.", clDone: "Удалено файлов: %.",
  fileGone: "🗑 файл удалён", vidMax: "Видео — не больше 20 МБ: снимайте короче или в меньшем качестве.",
  logT: "Журнал изменений баллов", logBtn: "Открыть журнал", logBtnS: "История", logHint: "Кто, когда и какой балл поставил, изменил или удалил.",
  logWhen: "Когда", logWho: "Кто", logWhat: "Что", logWas: "Было", logNow: "Стало", rx: "Пересдача",
  needSql6: "Запустите в Supabase файл supabase-update-6 (части 1–2).",
  mfaT: "Двухэтапный вход", mfaAsk: "Введите 6-значный код из приложения-аутентификатора (Google Authenticator и т. п.).", mfaBad: "Неверный код. Попробуйте ещё раз.",
  mfaOn: "включён", mfaOffS: "выключен", mfaOnHint: "При входе нужен пароль и код из приложения. Права администратора работают только после ввода кода.",
  mfaOff: "Выключить", mfaOffQ: "Выключить двухэтапный вход? Защита аккаунта станет слабее.",
  mfaWhy: "Под вашим логином видны пароли всех людей. Включите второй шаг: кроме пароля, при входе понадобится код из приложения на телефоне.",
  mfaEnable: "Включить", mfaScan: "1) Установите Google Authenticator (или другое приложение-аутентификатор). 2) Отсканируйте QR-код. 3) Введите код из приложения.",
  mfaKey: "Или введите ключ вручную:", mfaConfirm: "Подтвердить",
  credT: "Логины и пароли", credMiss: "Пароль не сохранён у % чел.: он был задан раньше. Можно задать им новые пароли — тогда они появятся здесь.",
  credBulk: "Задать новые пароли", credBulkQ: "Задать новые пароли для % человек? Их старые пароли перестанут работать — раздайте им новые.",
  credBad: "Не удалось задать пароль: %.", needSql5: "Чтобы пароли сохранялись, запустите в Supabase файл supabase-update-5.sql.",
  tchBtn: "Преподаватели из расписания", tchT: "Аккаунты преподавателей из расписания",
  tchInfo: "В расписании преподавателей: %1, уже есть аккаунт: %2, новых: %3. Снимите галочку, кого создавать не нужно. ФИО потом можно дополнить в таблице «Сотрудники».",
  tchNone: "У всех преподавателей из расписания уже есть аккаунты.", linking: "Привязываю предметы к преподавателям…",
  groups: "Группы", studsN: "Студентов", subjN: "Предметов", showGrp: "Показать студентов", addToGrpS: "Добавить", addToGrp: "Добавить в группу",
  syncBtn: "Загрузить предметы из расписания и записать на них студентов", syncBtnS: "Предметы", syncing: "Загружаю предметы из расписания…",
  syncDone: "Предметов группы: %1 (новых: %2), записей студентов на предметы: %3.", grpFromSch: "Из расписания: предметов — %. Они появятся у студентов автоматически.",
  grpNoSch: "Этой группы нет в расписании — предметы не добавятся автоматически.", pickGrp: "— выберите группу —", otherGrp: "Другая группа…", grpName: "Название группы",
  noGroups: "Групп пока нет. Нажмите «Добавить группу».", linked: "Привязано предметов к преподавателям: %.", findS: "Поиск предмета, группы или преподавателя",
  vedBtn: "Ведомость", vedT: "Ведомость", vedGrp: "Ведомость группы", dateL: "Дата", markL: "Оценка",
  needSql4: "Чтобы предметы из расписания работали, запустите в Supabase файл supabase-update-4.sql.",
  spec: "Специальность", specs: "Специальности", addSpec: "+ Добавить специальность",
  specsSub: "Список для групп студентов. Если изменить название, оно поменяется и у всех студентов с этой специальностью.",
  addGroup: "Добавить группу", grpT: "Новая группа студентов", fioList: "ФИО студентов — по одному в строке",
  fioPh: "Ахмедов Фаррух Рустамович\nСаидова Мадина Каримовна\n…", prep: "Подготовить", back: "Назад", createN: "Создать аккаунты: %",
  made: "Создано %1 из %2", dlCsv: "Скачать таблицу (Excel)", copyAll: "Копировать всё", done: "Готово", retry: "Повторить ошибки",
  noNames: "Впишите хотя бы одно ФИО.", grpNeed: "Укажите группу.", site: "Сайт",
  grpHint: "Наберите или вставьте ФИО — можно из сообщения, документа или таблицы. Логины и пароли появятся сами; после создания скачайте таблицу и раздайте студентам.",
  lbl: { image: "📷 Фото", video: "🎥 Видео", audio: "🎤 Голосовое", file: "📎 Файл" },
  sec: { home: "Главная", today: "Сегодня", search: "Поиск", history: "История", depts: "Кафедры", schedule: "Расписание", rooms: "Аудитории", calc: "Калькулятор баллов", journal: "Журнал преподавателя", dean: "Деканат", news: "Новости", apply: "Абитуриенту", scores: "Баллы студентов", ann: "Объявления", mat: "Материалы", chat: "Чат", subj: "Мои предметы (баллы)" }
},
tj: {
  ann: "Эълонҳо", mat: "Маводҳо", chat: "Чат", login: "Ворид шудан", cab: "Кабинет", subj: "Фанҳои ман", admin: "Админ",
  noCfg: "Сервер ҳоло пайваст нашудааст. Маъмури сомона бояд суроғаи Supabase-ро дар файли cloud.js нависад.",
  needLogin: "Ин бахш баъд аз ворид шудан дастрас аст.", pending: "Ҳисоб тасдиқи маъмурро интизор аст. Баъд аз тасдиқ маводҳо, чат ва баҳоҳо кушода мешаванд.",
  noAccess: "Ба ин бахш дастрасӣ нест.", loading: "Боргирӣ…", err: "Хато", saved: "Захира шуд", empty: "Ҳоло холӣ",
  inT: "Воридшавӣ", upT: "Бақайдгирӣ", lg: "Логин", pw: "Парол", pw2: "Паролро такрор кунед", fio: "Насаб Ном Номи падар",
  inBtn: "Ворид шудан", upBtn: "Ба қайд гирифтан", out: "Баромадан",
  lgHint: "Ҳарфҳои лотинӣ, рақамҳо, нуқта, тире; 3–30 аломат.", pwShort: "Парол — ҳадди ақал 8 аломат.", pwDiff: "Паролҳо мувофиқ нестанд.",
  badLogin: "Логин ё парол нодуруст аст.", upOk: "Ҳисоб сохта шуд. Интизор шавед, то маъмур онро тасдиқ кунад ва нақш диҳад.",
  role: { pending: "тасдиқро интизор", student: "донишҷӯ", teacher: "омӯзгор", admin: "маъмур" },
  dept: "Кафедра", grp: "Гурӯҳ", faculty: "Тамоми факулта", all: "Ҳама",
  annT: "Эълонҳои кафедраҳо", annSub: "Эълонҳои рӯз аз омӯзгорон. Ҳар кафедра эълонҳои худро менависад.",
  annNew: "Эълони нав", annPh: "Матни эълон", annDay: "Барои сана", post: "Нашр кардан", today: "Имрӯз", del: "Нест кардан", delQ: "Нест карда шавад?",
  deptAnn: "Эълонҳои кафедра",
  matT: "Маводҳо ва барномаҳо", matSub: "Маводҳои таълимӣ, барномаҳо, силлабусҳо ва тестҳои кафедраҳо.",
  kind: { material: "Мавод", program: "Барнома", syllabus: "Силлабус", test: "Тест" }, kindL: "Намуд",
  title: "Ном", file: "Файл", subject: "Фан", noSubject: "— бе фан —", upload: "Боргузорӣ", uploading: "Файл бор мешавад…",
  open: "Кушодан", dl: "Зеркашӣ", allowDl: "Иҷозати зеркашӣ", denyDl: "Манъи зеркашӣ",
  dlOn: "Зеркашӣ иҷозат аст", dlOff: "Танҳо дидан",
  noPreview: "Ин формат дар браузер намоиш дода намешавад. Маводҳоро дар PDF бор кунед.",
  testsHint: "Тестҳоро танҳо маъмур, муаллиф ва омӯзгори фан мебинанд.", maxSize: "Файл аз 50 МБ калон аст.",
  subjT: "Фанҳои ман", subjSub: "Силлабус, донишҷӯён ва баҳоҳо аз рӯи фанҳои шумо.", pick: "— интихоб кунед —", noSubj: "Ба шумо ҳоло фан таъин нашудааст. Онро маъмур таъин мекунад.",
  syl: "Силлабус", save: "Захира", studs: "Донишҷӯён", addSt: "Илова", grF: "Филтр аз рӯи гурӯҳ",
  grades: "Баҳоҳо", wk: "+ Ҳафта", r1: "Рубежи 1", r2: "Рубежи 2", ex: "Имтиҳон", tot: "Ҷамъ", st: "Донишҷӯ",
  grHint: "Баҳои рӯзона 0–10 барои ҳар рӯзи дарс гузошта мешавад. Рубежи 1 — баъд аз 8 ҳафта, рубежи 2 — баъд аз 16 ҳафта, баъд имтиҳон (0–100). Ҷамъ = миёнаи рубежҳо × 60% + имтиҳон × 40%. Баҳоҳо фавран захира мешаванд.",
  myGr: "Фанҳо ва баҳоҳои ман", wkS: "Ҳафтаина",
  chatT: "Чат", gen: "Умумӣ", newGrp: "Гурӯҳи нав", grpName: "Номи гурӯҳ", members: "Аъзоён", create: "Сохтан",
  rename: "Иваз кардани ном", delGrp: "Нест кардани гурӯҳ", msgPh: "Паём…", send: "Фиристодан", edit: "Таҳрир", edited: "таҳр.",
  leave: "Баромадан аз гурӯҳ", search: "Ҷустуҷӯ",
  admT: "Идоракунӣ", users: "Корбарон", subjects: "Фанҳо", teacher: "Омӯзгор", addSubj: "Илова кардани фан",
  newU: "Навҳо", roleL: "Нақш",
  banned: "Дастрасӣ баста аст. Ба маъмур муроҷиат кунед.", offline: "Ба сервер пайваст шуда натавонистем. Интернетро санҷед ва саҳифаро нав кунед.",
  loginOnly: "Воридшавӣ танҳо барои донишҷӯён ва кормандони факулта. Логин ва паролро маъмур медиҳад.",
  addStaff: "Илова кардани корманд", addStud: "Илова кардани донишҷӯ", staff: "Кормандон", students: "Донишҷӯён",
  pendingL: "Тасдиқро интизоранд", removed: "Несткардашудаҳо", restore: "Баргардондан", delUser: "Нест кардан",
  delUserQ: "«%» нест карда шавад? Ӯ дигар ворид шуда наметавонад. Баҳоҳо ва паёмҳо боқӣ мемонанд, дастрасиро дар бахши «Несткардашудаҳо» баргардондан мумкин аст.",
  pwBtn: "Парол", pwSetQ: "Пароли нав барои «%» (ҳадди ақал 8 аломат):", pwOk: "Парол иваз шуд",
  newStaffT: "Корманди нав", newStudT: "Донишҷӯи нав", genPw: "Сохтан", created: "Ҳисоб сохта шуд. Маълумоти воридшавиро супоред:",
  taken: "Ин логин аллакай банд аст.", copy: "Нусхабардорӣ", copied: "Нусха гирифта шуд", close: "Пӯшидан", findU: "Ҷустуҷӯ аз рӯи ном, логин ё гурӯҳ",
  perms: "Иҷозатҳо", permsSub: "Бахшҳоеро қайд кунед, ки донишҷӯён ва омӯзгорон баъд аз воридшавӣ мебинанд. Маъмур ҳамаро мебинад.",
  permStud: "Донишҷӯ", permTch: "Омӯзгор", section: "Бахш",
  sem: "Семестр", semStart: "Оғози семестр", semHint: "Рубежи 1 — баъд аз 8 ҳафта (аз %1), рубежи 2 — баъд аз 16 ҳафта (аз %2), баъд имтиҳон.",
  semNone: "Санаи оғози семестрро нишон диҳед — он гоҳ рубежҳо ва имтиҳон дар мӯҳлаташон кушода мешаванд.",
  needSql: "Аввал файли supabase-setup.sql-ро дар Supabase иҷро кунед (SQL Editor → Run). Бе он иҷозатҳо, нест кардани корбарон ва акс дар чат кор намекунанд.",
  day: "+ Рӯз", p1: "Ҳафтаи 1–8", p2: "Ҳафтаи 9–16", opensOn: "Аз % кушода мешавад", dayS: "Рӯзона",
  attach: "Акс ё видео", voice: "Паёми овозӣ", rec: "Сабт", cancel: "Бекор", sending: "Фиристода мешавад…",
  noRec: "Ин браузер овозро сабт карда наметавонад.", noMic: "Ба микрофон дастрасӣ нест. Онро дар танзимоти браузер иҷозат диҳед.",
  needSql3: "Барои захираи ихтисос дар Supabase файли supabase-update-3.sql-ро иҷро кунед.",
  atS: { p: "✓", a: "Н", l: "Д", e: "С" }, atL: { p: "ҳозир", a: "ғоиб", l: "дер омад", e: "сабаби узрнок" }, atT: "Давомот", atAll: "Боқимонда ҳама ҳозир",
  atHint: "✓ — ҳозир, Н — ғоиб, Д — дер омад, С — сабаби узрнок. Барои бекор кардан боз пахш кунед. Баҳои рӯзона фавран захира мешавад.",
  pairS: "ҷуфт", ljBtn: "Журнали дарс", needSql7: "Дар Supabase файли supabase-update-7-ро (қисмҳои 1–2) иҷро кунед.",
  myToday: "Дарсҳои ман имрӯз", nowS: "ҳозир", roomS: "синф", sunday: "Имрӯз якшанбе — дарс нест.", noLessons: "Имрӯз дарс нест.",
  noSubjLesson: "Фанҳои гурӯҳи % ҳоло сохта нашудаанд. Гурӯҳро дар «Админ» илова кунед ё он ҷо «🔄 Фанҳо»-ро пахш кунед.",
  exT: "Ҷадвали имтиҳонот", exSub: "Имтиҳонҳо ва аз нав супоридани гурӯҳҳо. Донишҷӯён ва омӯзгорон онро дар кабинет мебинанд.", exTeach: "Омӯзгор / комиссия", exNote: "Эзоҳ",
  exAdd: "Илова", exNone: "Ҳоло имтиҳон нест.", exNeed: "Гурӯҳ, фан ва санаро интихоб кунед.", myExams: "Имтиҳонҳои ман",
  dStud: "донишҷӯён бо баҳо", dAvg: "миёнаи натиҷа", dAbs: "Ғоибҳо", dGroups: "Аз рӯи гурӯҳҳо", dRisk: "Минтақаи хатар",
  dRiskSub: "Донишҷӯёне, ки баҳои Fx ё F доранд ё аз фан 4 ва зиёда ғоиб шудаанд.", dRiskNone: "Донишҷӯ дар минтақаи хатар нест.", rxSheet: "Ведомости аз нав супоридан", sign: "Имзо",
  dTeach: "Омӯзгорон: охирин гузоштани баҳо", dTeachSub: "Сурх — кайҳо (зиёда аз 14 рӯз) ё ҳеҷ гоҳ.", dLast: "Охирин", dNever: "ҳеҷ гоҳ",
  rxS: "Аз нав", rxHint: "Аз нав супоридани имтиҳон (барои Fx ва F). Дар натиҷа ҷои имтиҳонро мегирад.", abS: "Ғ",
  tabPeople: "Одамон", tabStudy: "Таҳсил", tabSettings: "Танзимот", tabSched: "Ҷадвал", tabStats: "Пешрафт",
  bkT: "Нусхаҳои эҳтиётӣ", bkBtn: "Зеркашии тамоми база", rsBtn: "Барқарор кардан аз нусха", bkNever: "Нусхаи эҳтиётии база ҳоло нест. Supabase дар тарифи ройгон нусха намегирад — онро ҳозир зеркашӣ кунед.",
  bkOld: "Нусхаи охирин — %. Нусхаи навро гиред: ҳафтае як бор.", bkLast: "Нусхаи охирин: %1 · сатрҳо: %2",
  bkHint: "Файли .json бо ҳамаи корбарон, фанҳо, баҳоҳо, давомот ва чат. Онро дар компютер ё абр нигоҳ доред.",
  bkTable: "Захира мешавад: %…", bkDone: "Нусха зеркашӣ шуд, сатрҳо: %.", rsBad: "Ин файли нусхаи эҳтиётии сомона нест.",
  rsQ: "Аз нусхаи %1 барқарор карда шавад? Илова ва нав карда мешавад: %2. Ҳеҷ чиз нест карда намешавад.", rsPart: "Барқарор мешавад: %…", rsDone: "Барқарор шуд.",
  stT: "Ҷой барои файлҳо", stUsed: "Банд: %1 аз 1 ГБ (%2%)", clOlder: "Нест кардани файлҳои чат, ки кӯҳнатар аз", months: "моҳ", clBtn: "Нест кардан",
  clNone: "Файлҳои кӯҳна нестанд.", clQ: "%1 файли чат, ки аз %2 моҳ кӯҳнатаранд, нест карда шаванд? Паёмҳо мемонанд, танҳо акс, видео ва овозҳо нест мешаванд.", clDone: "Файлҳо нест шуданд: %.",
  fileGone: "🗑 файл нест карда шуд", vidMax: "Видео — на зиёда аз 20 МБ: кӯтоҳтар ё бо сифати пасттар сабт кунед.",
  logT: "Журнали тағйири баҳоҳо", logBtn: "Кушодани журнал", logBtnS: "Таърих", logHint: "Кӣ, кай ва кадом баҳоро гузошт, иваз кард ё нест кард.",
  logWhen: "Кай", logWho: "Кӣ", logWhat: "Чӣ", logWas: "Буд", logNow: "Шуд", rx: "Аз нав супоридан",
  needSql6: "Дар Supabase файли supabase-update-6-ро (қисмҳои 1–2) иҷро кунед.",
  mfaT: "Воридшавии дуқадама", mfaAsk: "Рамзи 6-рақамаро аз барномаи аутентификатор (Google Authenticator ва ғ.) ворид кунед.", mfaBad: "Рамз нодуруст аст. Боз кӯшиш кунед.",
  mfaOn: "фаъол", mfaOffS: "хомӯш", mfaOnHint: "Ҳангоми воридшавӣ парол ва рамз аз барнома лозим аст. Ҳуқуқҳои маъмур танҳо баъд аз рамз кор мекунанд.",
  mfaOff: "Хомӯш кардан", mfaOffQ: "Воридшавии дуқадама хомӯш карда шавад? Ҳимояи ҳисоб заифтар мешавад.",
  mfaWhy: "Бо логини шумо паролҳои ҳама намоёнанд. Қадами дуюмро фаъол кунед: ғайр аз парол рамз аз барномаи телефон лозим мешавад.",
  mfaEnable: "Фаъол кардан", mfaScan: "1) Google Authenticator (ё барномаи дигар)-ро насб кунед. 2) QR-рамзро скан кунед. 3) Рамзро аз барнома ворид кунед.",
  mfaKey: "Ё калидро дастӣ ворид кунед:", mfaConfirm: "Тасдиқ",
  credT: "Логинҳо ва паролҳо", credMiss: "Парол захира нашудааст: % нафар (пеш гузошта шуда буд). Метавонед пароли нав гузоред — он гоҳ дар ин ҷо пайдо мешавад.",
  credBulk: "Гузоштани паролҳои нав", credBulkQ: "Барои % нафар пароли нав гузошта шавад? Паролҳои кӯҳнаашон кор намекунанд — паролҳои навро ба онҳо диҳед.",
  credBad: "Парол гузошта нашуд: %.", needSql5: "Барои захираи паролҳо дар Supabase файли supabase-update-5.sql-ро иҷро кунед.",
  tchBtn: "Омӯзгорон аз ҷадвал", tchT: "Ҳисобҳои омӯзгорон аз ҷадвал",
  tchInfo: "Омӯзгорон дар ҷадвал: %1, ҳисоб доранд: %2, нав: %3. Касеро, ки сохтан лозим нест, қайдро гиред. Ному насабро баъд дар ҷадвали «Кормандон» пурра кардан мумкин аст.",
  tchNone: "Ҳамаи омӯзгорони ҷадвал аллакай ҳисоб доранд.", linking: "Фанҳо ба омӯзгорон пайваст мешаванд…",
  groups: "Гурӯҳҳо", studsN: "Донишҷӯён", subjN: "Фанҳо", showGrp: "Нишон додани донишҷӯён", addToGrpS: "Илова", addToGrp: "Илова ба гурӯҳи",
  syncBtn: "Фанҳоро аз ҷадвал гирифтан ва донишҷӯёнро ба онҳо сабт кардан", syncBtnS: "Фанҳо", syncing: "Фанҳо аз ҷадвал бор мешаванд…",
  syncDone: "Фанҳои гурӯҳ: %1 (нав: %2), сабти донишҷӯён ба фанҳо: %3.", grpFromSch: "Аз ҷадвал: фанҳо — %. Онҳо ба донишҷӯён худкор пайдо мешаванд.",
  grpNoSch: "Ин гурӯҳ дар ҷадвал нест — фанҳо худкор илова намешаванд.", pickGrp: "— гурӯҳро интихоб кунед —", otherGrp: "Гурӯҳи дигар…", grpName: "Номи гурӯҳ",
  noGroups: "Ҳоло гурӯҳ нест. «Илова кардани гурӯҳ»-ро пахш кунед.", linked: "Фанҳо ба омӯзгорон пайваст шуданд: %.", findS: "Ҷустуҷӯи фан, гурӯҳ ё омӯзгор",
  vedBtn: "Ведомост", vedT: "Ведомост", vedGrp: "Ведомости гурӯҳи", dateL: "Сана", markL: "Баҳо",
  needSql4: "Барои кори фанҳо аз ҷадвал дар Supabase файли supabase-update-4.sql-ро иҷро кунед.",
  spec: "Ихтисос", specs: "Ихтисосҳо", addSpec: "+ Илова кардани ихтисос",
  specsSub: "Рӯйхат барои гурӯҳҳои донишҷӯён. Агар номро иваз кунед, он дар ҳамаи донишҷӯёни ин ихтисос низ иваз мешавад.",
  addGroup: "Илова кардани гурӯҳ", grpT: "Гурӯҳи нави донишҷӯён", fioList: "Ному насаби донишҷӯён — дар ҳар сатр як нафар",
  fioPh: "Аҳмедов Фаррух Рустамович\nСаидова Мадина Каримовна\n…", prep: "Омода кардан", back: "Бозгашт", createN: "Сохтани ҳисобҳо: %",
  made: "Сохта шуд %1 аз %2", dlCsv: "Зеркашии ҷадвал (Excel)", copyAll: "Нусхаи ҳама", done: "Тайёр", retry: "Такрори хатоҳо",
  noNames: "Ақаллан як ному насабро нависед.", grpNeed: "Гурӯҳро нишон диҳед.", site: "Сомона",
  grpHint: "Ному насабҳоро нависед ё гузоред — аз паём, ҳуҷҷат ё ҷадвал. Логин ва парол худкор пайдо мешаванд; пас аз сохтан ҷадвалро зеркашӣ карда ба донишҷӯён диҳед.",
  lbl: { image: "📷 Акс", video: "🎥 Видео", audio: "🎤 Паёми овозӣ", file: "📎 Файл" },
  sec: { home: "Асосӣ", today: "Имрӯз", search: "Ҷустуҷӯ", history: "Таърих", depts: "Кафедраҳо", schedule: "Ҷадвал", rooms: "Аудиторияҳо", calc: "Ҳисобкунаки баҳо", journal: "Журнали омӯзгор", dean: "Деканат", news: "Хабарҳо", apply: "Ба довталаб", scores: "Баҳоҳои донишҷӯён", ann: "Эълонҳо", mat: "Маводҳо", chat: "Чат", subj: "Фанҳои ман (баҳоҳо)" }
}};
function t(k) { var d = S[X.lang()] || S.ru; return d[k] !== undefined ? d[k] : S.ru[k]; }
function e(s) { return s == null ? "" : X.ea(s); }
function $(id) { return document.getElementById(id); }
function deptName(n) { return n ? X.dept(n - 1) : t("faculty"); }
function fdate(d) { return String(d || "").slice(0, 10).split("-").reverse().join("."); }
function ftime(ts) { var d = new Date(ts); return d.toLocaleDateString("ru-RU", { day: "2-digit", month: "2-digit" }) + " " + d.toLocaleTimeString("ru-RU", { hour: "2-digit", minute: "2-digit" }); }
function today() { var d = new Date(); d.setMinutes(d.getMinutes() - d.getTimezoneOffset()); return d.toISOString().slice(0, 10); }
function ymd(x) { return x.getFullYear() + "-" + ("0" + (x.getMonth() + 1)).slice(-2) + "-" + ("0" + x.getDate()).slice(-2); }
function addDays(d, n) { var x = new Date(d + "T12:00:00"); x.setDate(x.getDate() + n); return ymd(x); }
// семестр: рубеж 1 — после 8 недель, рубеж 2 — после 16 недель, потом экзамен
function semInfo() { var d = SET.sem; if (!d || !/^\d{4}-\d{2}-\d{2}$/.test(d)) return null; return { start: d, r1: addDays(d, 56), r2: addDays(d, 112) }; }
function opensOf(kind) { var si = semInfo(); if (!si || kind === "w") return null; var d = kind === "r1" ? si.r1 : si.r2; return today() < d ? d : null; }
function fsize(n) { return n > 1048576 ? (n / 1048576).toFixed(1) + " МБ" : Math.max(1, Math.round(n / 1024)) + " КБ"; }
// специальности: список задаёт администратор (по умолчанию — специальности факультета из списка ХГУ)
var DEF_SPECS = ["1-02 05 01 — Математика", "1-31 03 03-02 — Прикладная математика", "1-02 05 03-01 — Математика. Физика", "1-02 05 05 — Информатика"];
function specList() { return SET.specs || DEF_SPECS; }
function specOpts(sel) {
  var l = specList().slice(); if (sel && l.indexOf(sel) < 0) l.push(sel);
  return '<option value="">—</option>' + l.map(function (x) { return '<option value="' + e(x) + '"' + (x === sel ? " selected" : "") + '>' + e(x) + '</option>'; }).join("");
}
var SPEC_OK = null; // есть ли в базе колонка «специальность»
function specReady() {
  if (SPEC_OK) return Promise.resolve(true);
  return sb.from("profiles").select("spec").limit(1).then(function (r) { SPEC_OK = !r.error; return SPEC_OK; }, function () { return false; });
}
function setSpec(id, spec) { return spec ? sb.from("profiles").update({ spec: spec }).eq("id", id).then(function (r) { if (r.error) throw r.error; }) : Promise.resolve(); }
function deptOpts(sel, withFaculty) {
  var h = withFaculty ? '<option value="">' + e(t("faculty")) + '</option>' : '';
  for (var i = 1; i <= ((window.T && window.T.ru && window.T.ru.d && window.T.ru.d.length) || 6); i++) h += '<option value="' + i + '"' + (String(sel) === String(i) ? " selected" : "") + '>' + e(X.dept(i - 1)) + '</option>';
  return h;
}
function msg(el, text, bad) { if (el) { el.textContent = text || ""; el.className = "cl-msg" + (bad ? " bad" : " ok"); } }
function fail(el, err) { msg(el, t("err") + ": " + ((err && err.message) || err), true); }

/* ---------- стили ---------- */
var css = document.createElement("style");
css.textContent =
".cl-f{display:flex;flex-direction:column;gap:10px}.cl-f input,.cl-f select,.cl-f textarea,.cl-in{padding:10px 12px;border-radius:12px;border:1px solid var(--line);background:var(--card);color:var(--text);font:inherit;font-size:16px;width:100%;min-width:0}" +
".cl-f textarea{min-height:90px;resize:vertical}.cl-msg{margin:4px 0 0;font-size:14px}.cl-msg.bad{color:#be123c}.cl-msg.ok{color:#047857}" +
".cl-two{display:grid;grid-template-columns:repeat(auto-fit,minmax(280px,1fr));gap:16px}.cl-it{position:relative;padding:14px 16px;margin-bottom:10px}" +
".cl-it .meta{font-size:13px;color:var(--muted);margin-top:6px}.cl-it p{white-space:pre-wrap;color:var(--text);font-size:15px}" +
".cl-act{display:flex;gap:6px;flex-wrap:wrap;margin-top:10px}.cl-b{border:1px solid var(--line);background:var(--card);color:var(--text);border-radius:999px;padding:6px 14px;font:inherit;font-size:14px;cursor:pointer}" +
".cl-b:hover{border-color:var(--accent)}.cl-b.pri{background:var(--accent);border-color:var(--accent);color:#fff}.cl-b.dng{color:#be123c}" +
".cl-day{font-weight:700;color:var(--accent);margin:18px 0 8px}.cl-tag{display:inline-block;border-radius:999px;padding:0 9px;font-size:12px;font-weight:600;background:var(--line);color:var(--text);margin-right:6px}" +
".cl-chat{display:grid;grid-template-columns:240px 1fr;gap:14px;min-height:60vh}@media(max-width:720px){.cl-chat{grid-template-columns:1fr}}" +
".cl-rooms{display:flex;flex-direction:column;gap:6px}.cl-room{text-align:left;border:1px solid var(--line);background:var(--card);color:var(--text);border-radius:12px;padding:10px 12px;font:inherit;cursor:pointer}" +
".cl-room.on{border-color:var(--accent);background:color-mix(in srgb,var(--accent) 10%,var(--card))}" +
".cl-msgs{display:flex;flex-direction:column;height:60vh;padding:0;overflow:hidden}.cl-ml{flex:1;overflow-y:auto;padding:14px}" +
".cl-m{margin-bottom:10px;max-width:85%}.cl-m.me{margin-left:auto;text-align:right}.cl-m .bb{display:inline-block;text-align:left;background:color-mix(in srgb,var(--accent) 9%,var(--card));border:1px solid var(--line);border-radius:14px;padding:8px 12px;white-space:pre-wrap;word-break:break-word}" +
".cl-m .who{font-size:12px;color:var(--muted)}.cl-m .who button{background:none;border:0;color:var(--muted);cursor:pointer;font-size:12px;padding:0 4px}" +
".cl-send{display:flex;gap:8px;border-top:1px solid var(--line);padding:10px}.cl-send textarea{flex:1;min-height:44px;max-height:140px;resize:vertical}" +
".cl-pick{max-height:220px;overflow:auto;border:1px solid var(--line);border-radius:12px;padding:6px 10px}.cl-pick label{display:flex;gap:8px;align-items:center;padding:3px 0;font-size:15px;color:var(--text)}" +
".cl-viewer iframe,.cl-viewer img{width:100%;height:75vh;border:0;border-radius:10px;background:#fff;object-fit:contain}" +
".cl-tbl td input{width:62px;padding:6px;border-radius:8px;border:1px solid var(--line);background:var(--card);color:var(--text);font:inherit;text-align:center}" +
".cl-tbl td input.sv{border-color:#047857}.cl-tbl td input.er{border-color:#be123c}" +
".cl-ann-strip{margin-top:18px}" +
".cl-login{max-width:420px;margin:0 auto}.cl-note{font-size:14px;color:var(--muted);margin:0}" +
".cl-bar{display:flex;gap:8px;flex-wrap:wrap;margin:6px 0 14px}.cl-warn{border-left:4px solid #b45309}" +
".cl-tbl td input.lk{opacity:.45;cursor:not-allowed}.cl-tbl th.grp{font-size:12px;color:var(--muted);font-weight:600}" +
".cl-perm td{text-align:center}.cl-perm td.nm{text-align:left}.cl-perm input{width:20px;height:20px;cursor:pointer}" +
".cl-ib{border:1px solid var(--line);background:var(--card);color:var(--text);border-radius:12px;min-width:44px;font-size:20px;cursor:pointer;padding:0 8px}" +
".cl-ib.on{background:#be123c;border-color:#be123c;color:#fff}.cl-st{font-size:13px;color:var(--muted);padding:0 10px 8px}" +
".cl-m .bb img,.cl-m .bb video{display:block;max-width:min(320px,100%);max-height:320px;border-radius:10px;margin:2px 0 4px;background:#000;cursor:pointer}" +
".cl-m .bb audio{display:block;width:260px;max-width:100%;margin:2px 0 4px}.cl-m .bb a{color:var(--accent)}" +
".cl-ut select,#stbl select{max-width:190px}.cl-ut td,#stbl td{white-space:nowrap}" +
".cl-tabs{display:flex;gap:6px;flex-wrap:wrap;margin:4px 0 14px;position:sticky;top:56px;z-index:5;background:var(--bg);padding:6px 0}.cl-tabs .cl-b.on{background:var(--accent);border-color:var(--accent);color:#fff}" +
".at-b{min-width:40px;padding:6px 8px}.at-b.on.p{background:#047857;border-color:#047857;color:#fff}.at-b.on.a{background:#be123c;border-color:#be123c;color:#fff}.at-b.on.l{background:#b45309;border-color:#b45309;color:#fff}.at-b.on.e{background:#475569;border-color:#475569;color:#fff}" +
".cl-big{position:fixed;inset:0;background:rgba(0,0,0,.88);display:flex;align-items:center;justify-content:center;z-index:99;cursor:zoom-out}.cl-big img{max-width:96vw;max-height:94vh}";
document.head.appendChild(css);

/* ---------- состояние ---------- */
var sb = null, USER = null, ME = null, CH = null, ROOM = null, SUBJ = null;
var READY = !!(CFG.url && CFG.key && window.supabase);
var ROUTES = { ann: 1, mat: 1, chat: 1, subj: 1, admin: 1, login: 1 };

var AUTH = false; // сессия уже проверена
var MFA_NEED = false; // нужен код из приложения (двухэтапный вход)
var SET = { perms: null, sem: null, ok: true }; // настройки сайта из таблицы mf_settings

function role() { return ME ? ME.role : null; }
function isMember() { return !!ME && !ME.blocked && ME.role !== "pending" && !MFA_NEED; }
function isAdmin() { return isMember() && ME.role === "admin"; }
function isTeacher() { return isMember() && ME.role === "teacher"; }
function live(p) { return p && !p.blocked; }
function needSql(err) { var m = String((err && (err.message || err.code)) || err || ""); return /does not exist|schema cache|PGRST20[25]|42P01|42883|Bucket not found/i.test(m); }
function errText(err) { return needSql(err) ? t("needSql") : t("err") + ": " + ((err && err.message) || err); }

// Supabase отдаёт не больше 1000 строк за запрос — забираем всё по страницам.
// mk() должна каждый раз возвращать новый запрос с устойчивой сортировкой.
function fetchAll(mk, size) {
  size = size || 1000;
  var out = [];
  function page(from) {
    return mk().range(from, from + size - 1).then(function (r) {
      if (r.error) throw r.error;
      var d = r.data || []; out = out.concat(d);
      return d.length < size ? out : page(from + size);
    });
  }
  return page(0);
}
// то же, но в виде { data, error }, как обычный ответ Supabase
function allRows(mk) { return fetchAll(mk).then(function (d) { return { data: d, error: null }; }, function (err) { return { data: null, error: err }; }); }
function loadSettings() {
  return sb.from("mf_settings").select("*").then(function (r) {
    SET.ok = !r.error; SET.perms = null; SET.sem = null; SET.specs = null;
    (r.data || []).forEach(function (x) {
      if (x.key === "perms") SET.perms = x.value;
      if (x.key === "semester") SET.sem = x.value && x.value.start || null;
      if (x.key === "specs" && x.value && Array.isArray(x.value.list)) SET.specs = x.value.list;
      if (x.key === "backup") SET.backup = x.value;
    });
  }, function () { SET.ok = false; });
}
function loadMe() {
  if (!sb) return Promise.resolve();
  return sb.auth.getSession().then(function (r) {
    var s = r.data && r.data.session; USER = s ? s.user : null;
    if (!USER) { ME = null; return; }
    return Promise.all([sb.from("profiles").select("*").eq("id", USER.id).maybeSingle(), loadSettings()]).then(function (rs) {
      ME = rs[0].data || null; MFA_NEED = false;
      if (ME && ME.blocked) { ME = null; USER = null; return sb.auth.signOut(); }
      rememberGroup();
      // администратор с включённым вторым шагом должен ввести код
      if (ME && ME.role === "admin") return mfaState().then(function (st) { MFA_NEED = !!(st.ok && st.need && st.verified.length); });
    });
  }).catch(function () { ME = null; });
}

/* ---------- разрешения ---------- */
// разделы сайта, которые администратор открывает студентам и преподавателям
var SECS = ["home", "today", "search", "history", "depts", "schedule", "rooms", "calc", "journal", "dean", "news", "apply", "scores", "ann", "mat", "chat", "subj"];
var DEF = {
  student: SECS.filter(function (s) { return s !== "journal" && s !== "subj"; }),
  teacher: SECS.slice()
};
function permsFor(r) { var p = SET.perms && SET.perms[r]; return Array.isArray(p) ? p : (DEF[r] || []); }
function secOf(r) {
  if (!r) return "home";
  if (/^d[1-6]$/.test(r)) return "depts";
  if (/^u-[a-z0-9]+$/i.test(r)) return "scores";
  if (r === "teacher") return "journal";
  return r;
}
function allowed(r) {
  var s = secOf(r);
  if (s === "login") return true;
  if (!isMember()) return false;
  if (isAdmin()) return true;
  if (s === "admin") return false;
  if (s === "subj" && !isTeacher()) return false;
  return permsFor(ME.role).indexOf(s) > -1;
}
function landing() {
  if (!isMember()) return "login";
  var l = ["home"].concat(SECS).filter(allowed);
  return l.length ? l[0] : "login";
}

/* ---------- меню ---------- */
function nav(r) {
  var n = $("nav"), th = $("thb");
  if (!n) return;
  function a(h, l) { return allowed(h) ? '<a href="#' + h + '" class="' + (r === h ? "on" : "") + '">' + e(l) + '</a>' : ''; }
  var h = a("ann", t("ann")) + a("mat", t("mat")) + a("chat", t("chat")) + a("subj", t("subj")) + a("admin", t("admin"));
  h += '<a href="#login" class="' + (r === "login" ? "on" : "") + '">' + e(ME ? "👤 " + t("cab") : t("login")) + '</a>';
  if (th) th.insertAdjacentHTML("beforebegin", h); else n.insertAdjacentHTML("beforeend", h);
  if (!READY) return;
  // убираем из меню разделы, к которым нет разрешения
  [].forEach.call(n.querySelectorAll(":scope > a[href^='#']"), function (el) { if (!allowed(el.getAttribute("href").slice(1))) el.remove(); });
  // журнал преподавателя показываем, если он разрешён
  if (allowed("journal") && !n.querySelector('a[href="#journal"]')) {
    var lab = (window.T && window.T[X.lang()] && window.T[X.lang()].jr) || t("sec").journal, ref = n.querySelector('a[href="#dean"]') || n.querySelector('a[href="#login"]');
    if (ref) ref.insertAdjacentHTML("beforebegin", '<a href="#journal" class="' + (r === "journal" ? "on" : "") + '">' + e(lab) + '</a>');
  }
}

/* ---------- маршруты ---------- */
function shell(title, sub) {
  return '<main class="v"><h2>' + e(title) + '</h2>' + (sub ? '<p class="sub">' + e(sub) + '</p>' : '') + '<div id="clv"><p class="sub">' + e(t("loading")) + '</p></div></main>';
}
function view(r) {
  if (!ROUTES[r]) return null;
  if (r === "ann") return shell(t("annT"), t("annSub"));
  if (r === "mat") return shell(t("matT"), t("matSub"));
  if (r === "chat") return shell(t("chatT"));
  if (r === "subj") return shell(t("subjT"), t("subjSub"));
  if (r === "admin") return shell(t("admT"));
  return shell(ME ? t("cab") : t("login"));
}
function gate(needMember) {
  var v = $("clv");
  if (!READY) { v.innerHTML = '<div class="card"><p>' + e(t("noCfg")) + '</p></div>'; return false; }
  if (!needMember) return true;
  if (!ME) { v.innerHTML = '<div class="card"><p>' + e(t("needLogin")) + '</p><div class="cl-act"><a class="cl-b pri" href="#login">' + e(t("login")) + '</a></div></div>'; return false; }
  if (MFA_NEED) { location.replace("#login"); return false; }
  if (!isMember()) { v.innerHTML = '<div class="card"><p>' + e(t("pending")) + '</p></div>'; return false; }
  return true;
}
function bind(r) {
  if (r === "today" && isMember()) {
    var mn = document.querySelector("#app main"), hh = mn && mn.querySelector(".ctl");
    if (hh && !$("mytd2")) { hh.insertAdjacentHTML("beforebegin", '<div id="mytd2"></div>'); todayCard($("mytd2")); }
  }
  if (CH && r !== "chat") { sb.removeChannel(CH); CH = null; }
  if (REC && r !== "chat") stopRec(false);
  var m = /^d([1-6])$/.exec(r);
  if (m) return deptAnn(+m[1]);
  if (!ROUTES[r]) return;
  if (r === "ann") return annV();
  if (r === "login") return loginV();
  if (!gate(true)) return;
  if (r === "mat") return matV();
  if (r === "chat") return chatV();
  if (r === "subj") return (isTeacher() || isAdmin()) ? subjV() : noAccess();
  if (r === "admin") return isAdmin() ? adminV() : noAccess();
}
function noAccess() { $("clv").innerHTML = '<div class="card"><p>' + e(t("noAccess")) + '</p></div>'; }

/* ---------- вход и кабинет ---------- */
function loginV() {
  if (!gate(false)) return;
  var v = $("clv");
  if (!ME) {
    v.innerHTML = '<form class="card cl-f cl-login" id="fin"><h3>' + e(t("inT")) + '</h3><p class="cl-note">' + e(t("loginOnly")) + '</p>' +
      '<input name="l" placeholder="' + e(t("lg")) + '" autocomplete="username" autocapitalize="none" spellcheck="false" required>' +
      '<input name="p" type="password" placeholder="' + e(t("pw")) + '" autocomplete="current-password" required>' +
      '<button class="btn2">' + e(t("inBtn")) + '</button><p class="cl-msg" id="min"></p></form>';
    $("fin").onsubmit = function (ev) {
      ev.preventDefault(); var f = ev.target, l = f.l.value.trim().toLowerCase(), btn = f.querySelector("button");
      if (!l || !f.p.value) return;
      msg($("min"), t("loading")); btn.disabled = true;
      sb.auth.signInWithPassword({ email: l + "@" + DOMAIN, password: f.p.value }).then(function (r) {
        if (r.error) { btn.disabled = false; return msg($("min"), /banned/i.test(r.error.message) ? t("banned") : t("badLogin"), true); }
        return loadMe().then(function () {
          btn.disabled = false;
          if (!ME) return msg($("min"), t("banned"), true);
          LAST = who();
          if (MFA_NEED) return X.render();
          var to = landing();
          if (to !== "login" && location.hash !== "#" + to) location.hash = to; else X.render();
        });
      }).catch(function (err) { btn.disabled = false; fail($("min"), err); });
    };
    return;
  }
  if (MFA_NEED) return mfaPrompt(function () {
    MFA_NEED = false; LAST = who();
    var to = landing();
    if (to !== "login" && location.hash !== "#" + to) location.hash = to; else X.render();
  });
  var h = '<div class="card"><h3 style="font-size:20px">' + e(ME.full_name || ME.login) + '</h3><p>' + e(t("lg")) + ': ' + e(ME.login) + ' · ' + e(t("role")[ME.role]) +
    (ME.dept ? ' · ' + e(deptName(ME.dept)) : '') + (ME.grp ? ' · ' + e(t("grp")) + ' ' + e(ME.grp) : '') + '</p>' + (ME.spec ? '<p>' + e(t("spec")) + ': ' + e(ME.spec) + '</p>' : '') +
    (ME.role === "pending" ? '<p style="margin-top:10px;color:var(--text)">' + e(t("pending")) + '</p>' : '') +
    '<div class="cl-act">' + ((isTeacher() || isAdmin()) ? '<a class="cl-b" href="#subj">' + e(t("subj")) + '</a>' : '') + (isAdmin() ? '<a class="cl-b" href="#admin">' + e(t("admin")) + '</a>' : '') +
    '<button class="cl-b dng" id="bout">' + e(t("out")) + '</button></div></div>' + '<div id="mytd" style="margin-top:14px"></div><div id="myex"></div>' + (isAdmin() ? '<div id="mfac"></div>' : '') + '<div id="myg"></div>';
  v.innerHTML = h;
  if ($("mfac")) mfaCard($("mfac"));
  if (isMember()) { todayCard($("mytd")); (ME.role === "student" ? Promise.resolve() : subjCache().catch(function () {})).then(function () { if ($("myex")) myExams($("myex")); }); }
  $("bout").onclick = function () { sb.auth.signOut().then(function () { USER = ME = null; X.render(); }); };
  if (isMember()) myGrades();
}
function myGrades() {
  Promise.all([
    sb.from("enrollments").select("subject_id, subjects(name, dept)").eq("student_id", ME.id),
    allRows(function () { return sb.from("grades").select("*").eq("student_id", ME.id).order("subject_id").order("kind").order("day"); }),
    allRows(function () { return sb.from("mf_attendance").select("subject_id, status").eq("student_id", ME.id).order("subject_id").order("day").order("slot"); })
  ]).then(function (rs) {
    var en = rs[0].data || [], gr = rs[1].data || [], si = semInfo(), AB = {};
    (rs[2].data || []).forEach(function (x) { if (x.status === "a") AB[x.subject_id] = (AB[x.subject_id] || 0) + 1; });
    if (!en.length || !$("myg")) return;
    function wl(arr) { return arr.length ? arr.map(function (q) { return fdate(q.day).slice(0, 5) + " — <b>" + (+q.value) + "</b>"; }).join(", ") : "—"; }
    var h = '<h2>' + e(t("myGr")) + '</h2><div class="grid">';
    en.forEach(function (x) {
      var g = gr.filter(function (q) { return q.subject_id === x.subject_id; }), o = {}, w = [];
      g.forEach(function (q) { if (q.kind === "w") w.push(q); else o[q.kind] = +q.value; });
      w.sort(function (a, b) { return a.day < b.day ? -1 : 1; });
      function rv(k) { if (o[k] != null) return '<b>' + o[k] + '</b>'; var d = opensOf(k); return d ? '<span class="sub">' + e(t("opensOn").replace("%", fdate(d))) + '</span>' : '<b>—</b>'; }
      h += '<div class="card"><h3>' + e(x.subjects ? x.subjects.name : "") + '</h3>';
      if (si) {
        var w1 = w.filter(function (q) { return q.day < si.r1; }), w2 = w.filter(function (q) { return q.day >= si.r1; });
        h += '<p><b>' + e(t("p1")) + '</b> · ' + e(t("dayS")) + ': ' + wl(w1) + '</p><p>' + e(t("r1")) + ': ' + rv("r1") + '</p>' +
          '<p style="margin-top:6px"><b>' + e(t("p2")) + '</b> · ' + e(t("dayS")) + ': ' + wl(w2) + '</p><p>' + e(t("r2")) + ': ' + rv("r2") + '</p>' +
          '<p style="margin-top:6px">' + e(t("ex")) + ': ' + rv("ex") + '</p>';
      } else {
        h += (w.length ? '<p>' + e(t("dayS")) + ': ' + wl(w) + '</p>' : '') +
          '<p>' + e(t("r1")) + ': ' + rv("r1") + ' · ' + e(t("r2")) + ': ' + rv("r2") + ' · ' + e(t("ex")) + ': ' + rv("ex") + '</p>';
      }
      var mk = mark(o);
      h += (o.rx != null ? '<p>' + e(t("rx")) + ': <b>' + o.rx + '</b></p>' : '') + '<p style="margin-top:6px;color:var(--text)">' + e(t("tot")) + ': <b>' + total(o) + '</b>' + (mk ? ' · ' + e(t("markL")) + ': <b>' + mk + '</b>' : '') + '</p>' +
        (AB[x.subject_id] ? '<p class="sub">' + e(t("dAbs")) + ': ' + AB[x.subject_id] + '</p>' : '') + '</div>';
    });
    $("myg").innerHTML = h + '</div>';
  });
}
function total(o) {
  if (o.r1 == null && o.r2 == null && o.ex == null && o.rx == null) return "—";
  var r = [o.r1, o.r2].filter(function (x) { return x != null; }), avg = r.length ? r.reduce(function (a, b) { return a + b; }, 0) / 2 : 0;
  var ex = o.rx != null ? o.rx : (o.ex || 0); // пересдача заменяет экзамен
  return (Math.round((avg * 0.6 + ex * 0.4) * 10) / 10).toString();
}

/* ---------- объявления ---------- */
function annCard(a) {
  var can = isAdmin() || (ME && a.author_id === ME.id);
  return '<div class="card cl-it"><p>' + e(a.body) + '</p><div class="meta"><span class="cl-tag">' + e(deptName(a.dept)) + '</span>' + e(a.author_name) + ' · ' + ftime(a.created_at) + '</div>' +
    (can ? '<div class="cl-act"><button class="cl-b dng" data-ad="' + a.id + '">' + e(t("del")) + '</button></div>' : '') + '</div>';
}
function annList(rows) {
  var by = {}, days = [];
  rows.forEach(function (a) { if (!by[a.day]) { by[a.day] = []; days.push(a.day); } by[a.day].push(a); });
  if (!days.length) return '<p class="sub">' + e(t("empty")) + '</p>';
  return days.map(function (d) { return '<div class="cl-day">' + (d === today() ? e(t("today")) + ' · ' : '') + fdate(d) + '</div>' + by[d].map(annCard).join(""); }).join("");
}
function bindAnnDel(root, after) {
  root.onclick = function (ev) {
    var id = ev.target.dataset && ev.target.dataset.ad; if (!id || !confirm(t("delQ"))) return;
    sb.from("announcements").delete().eq("id", id).then(after);
  };
}
var AF = "";
function annV() {
  if (!gate(false)) return;
  var v = $("clv"), canPost = isAdmin() || (isTeacher() && ME.dept);
  var h = '<div class="ctl"><label>' + e(t("dept")) + '<select id="afl"><option value="">' + e(t("all")) + '</option><option value="0"' + (AF === "0" ? " selected" : "") + '>' + e(t("faculty")) + '</option>' + deptOpts(AF) + '</select></label></div>';
  if (canPost) h += '<form class="card cl-f" id="fan" style="margin-bottom:18px"><h3>' + e(t("annNew")) + '</h3>' +
    (isAdmin() ? '<select name="d">' + deptOpts(ME.dept || "", true) + '</select>' : '<p class="sub" style="margin:0">' + e(deptName(ME.dept)) + '</p>') +
    '<textarea name="b" maxlength="1000" placeholder="' + e(t("annPh")) + '" required></textarea><label class="sub" style="margin:0">' + e(t("annDay")) + ' <input name="day" type="date" value="' + today() + '" style="width:auto"></label><button class="btn2">' + e(t("post")) + '</button><p class="cl-msg" id="man"></p></form>';
  h += '<div id="alist"><p class="sub">' + e(t("loading")) + '</p></div>';
  v.innerHTML = h;
  function load() {
    var q = sb.from("announcements").select("*").gte("day", new Date(Date.now() - 30 * 864e5).toISOString().slice(0, 10)).order("day", { ascending: false }).order("created_at", { ascending: false }).limit(200);
    if (AF === "0") q = q.is("dept", null); else if (AF) q = q.eq("dept", +AF);
    q.then(function (r) { $("alist").innerHTML = r.error ? '<p class="bad">' + e(r.error.message) + '</p>' : annList(r.data || []); });
  }
  $("afl").onchange = function () { AF = this.value; load(); };
  if (canPost) $("fan").onsubmit = function (ev) {
    ev.preventDefault(); var f = ev.target, d = isAdmin() ? (f.d.value ? +f.d.value : null) : ME.dept;
    sb.from("announcements").insert({ dept: d, body: f.b.value.trim(), day: f.day.value || today() }).then(function (r) {
      if (r.error) return fail($("man"), r.error);
      f.b.value = ""; msg($("man"), t("saved")); load();
    });
  };
  bindAnnDel($("alist"), load);
  load();
}
function deptAnn(n) {
  if (!READY) return;
  var main = document.querySelector("#app main"); if (!main) return;
  var box = document.createElement("div"); box.className = "cl-ann-strip";
  var h2 = main.querySelector("h2"); h2 ? main.insertBefore(box, h2) : main.appendChild(box);
  function load() {
    sb.from("announcements").select("*").eq("dept", n).gte("day", today()).order("day").order("created_at", { ascending: false }).limit(10).then(function (r) {
      var rows = r.data || [];
      box.innerHTML = rows.length ? '<h2>📌 ' + e(t("deptAnn")) + '</h2>' + annList(rows) : '';
    });
  }
  bindAnnDel(box, load); load();
}

/* ---------- материалы ---------- */
var MF = { d: "", k: "", s: "" };
function matV() {
  var v = $("clv"), canUp = isAdmin() || isTeacher();
  var subjQ = canUp ? allRows(function () { return sb.from("subjects").select("*").order("name").order("id"); }).then(function (r) { return { data: (r.data || []).filter(function (s) { return isAdmin() || mySubj(s); }) }; }) : Promise.resolve({ data: [] });
  Promise.all([subjQ, sb.from("subjects").select("id,name").order("name")]).then(function (rs) {
    var mine = rs[0].data || [], all = rs[1].data || [], sn = {};
    all.forEach(function (s) { sn[s.id] = s.name; });
    var kinds = Object.keys(t("kind"));
    var h = '<div class="ctl"><label>' + e(t("dept")) + '<select id="mfd"><option value="">' + e(t("all")) + '</option>' + deptOpts(MF.d) + '</select></label>' +
      '<label>' + e(t("kindL")) + '<select id="mfk"><option value="">' + e(t("all")) + '</option>' + kinds.map(function (k) { return '<option value="' + k + '"' + (MF.k === k ? " selected" : "") + '>' + e(t("kind")[k]) + '</option>'; }).join("") + '</select></label>' +
      '<label>' + e(t("subject")) + '<select id="mfs"><option value="">' + e(t("all")) + '</option>' + all.map(function (s) { return '<option value="' + s.id + '"' + (String(MF.s) === String(s.id) ? " selected" : "") + '>' + e(s.name) + '</option>'; }).join("") + '</select></label></div>';
    if (canUp) h += '<form class="card cl-f" id="fmu" style="margin-bottom:18px"><h3>' + e(t("upload")) + '</h3>' +
      '<input name="ti" placeholder="' + e(t("title")) + '" maxlength="200" required>' +
      '<select name="k">' + kinds.map(function (k) { return '<option value="' + k + '">' + e(t("kind")[k]) + '</option>'; }).join("") + '</select>' +
      '<select name="s"><option value="">' + e(t("noSubject")) + '</option>' + mine.map(function (s) { return '<option value="' + s.id + '">' + e(s.name) + '</option>'; }).join("") + '</select>' +
      (isAdmin() ? '<select name="d">' + deptOpts(ME.dept || 1) + '</select>' : '') +
      '<input name="f" type="file" required><p class="sub" style="margin:0;font-size:13px">' + e(t("testsHint")) + '</p><button class="btn2">' + e(t("upload")) + '</button><p class="cl-msg" id="mmu"></p></form>';
    h += '<div id="mlist"></div>';
    v.innerHTML = h;
    ["mfd", "mfk", "mfs"].forEach(function (id) { $(id).onchange = function () { MF[id.slice(2)] = this.value; list(); }; });
    if (canUp) $("fmu").onsubmit = function (ev) {
      ev.preventDefault(); var f = ev.target, file = f.f.files[0], mm = $("mmu");
      if (!file) return;
      if (file.size > 52428800) return msg(mm, t("maxSize"), true);
      var sid = f.s.value ? +f.s.value : null, subj = mine.filter(function (s) { return s.id === sid; })[0];
      var dept = subj && subj.dept ? subj.dept : (isAdmin() ? +f.d.value : ME.dept);
      var ext = (file.name.match(/\.[A-Za-z0-9]{1,8}$/) || [""])[0].toLowerCase();
      var path = ME.id + "/" + Date.now() + "-" + Math.random().toString(36).slice(2, 8) + ext;
      msg(mm, t("uploading"));
      sb.storage.from("materials").upload(path, file, { contentType: file.type || "application/octet-stream" }).then(function (r) {
        if (r.error) throw r.error;
        return sb.from("materials").insert({ title: f.ti.value.trim(), kind: f.k.value, dept: dept, subject_id: sid, path: path, mime: file.type || "", size: file.size });
      }).then(function (r) {
        if (r.error) { sb.storage.from("materials").remove([path]); throw r.error; }
        f.reset(); msg(mm, t("saved")); list();
      }).catch(function (err) { fail(mm, err); });
    };
    function list() {
      var q = sb.from("materials").select("*").order("created_at", { ascending: false }).limit(300);
      if (MF.d) q = q.eq("dept", +MF.d);
      if (MF.k) q = q.eq("kind", MF.k);
      if (MF.s) q = q.eq("subject_id", +MF.s);
      q.then(function (r) {
        var rows = r.data || [];
        $("mlist").innerHTML = r.error ? '<p class="bad">' + e(r.error.message) + '</p>' : rows.length ? '<div class="grid">' + rows.map(function (m) {
          var own = m.uploaded_by === ME.id, canDl = m.allow_download || isAdmin() || own;
          return '<div class="card cl-it"><span class="cl-tag">' + e(t("kind")[m.kind]) + '</span><h3 style="margin-top:6px">' + e(m.title) + '</h3><div class="meta">' + e(deptName(m.dept)) + (m.subject_id && sn[m.subject_id] ? ' · ' + e(sn[m.subject_id]) : '') + ' · ' + fsize(m.size) + ' · ' + fdate(m.created_at) + '<br>' + (m.allow_download ? '⬇ ' + e(t("dlOn")) : '👁 ' + e(t("dlOff"))) + '</div>' +
            '<div class="cl-act"><button class="cl-b pri" data-mo="' + m.id + '">' + e(t("open")) + '</button>' + (canDl ? '<button class="cl-b" data-mdl="' + m.id + '">' + e(t("dl")) + '</button>' : '') +
            (isAdmin() ? '<button class="cl-b" data-mt="' + m.id + '">' + e(m.allow_download ? t("denyDl") : t("allowDl")) + '</button>' : '') +
            ((isAdmin() || own) ? '<button class="cl-b dng" data-mx="' + m.id + '">' + e(t("del")) + '</button>' : '') + '</div></div>';
        }).join("") + '</div>' : '<p class="sub">' + e(t("empty")) + '</p>';
        $("mlist").onclick = function (ev) {
          var d = ev.target.dataset || {}, id = +(d.mo || d.mdl || d.mt || d.mx); if (!id) return;
          var m = rows.filter(function (x) { return x.id === id; })[0]; if (!m) return;
          if (d.mo) openMat(m);
          else if (d.mdl) sb.storage.from("materials").createSignedUrl(m.path, 60, { download: m.title + ((m.path.match(/\.[a-z0-9]+$/) || [""])[0]) }).then(function (r) { if (r.data) location.href = r.data.signedUrl; });
          else if (d.mt) sb.from("materials").update({ allow_download: !m.allow_download }).eq("id", id).then(list);
          else if (d.mx && confirm(t("delQ"))) sb.from("materials").delete().eq("id", id).then(function (r) { if (!r.error) sb.storage.from("materials").remove([m.path]); list(); });
        };
      });
    }
    list();
  });
}
function openMat(m) {
  var mime = m.mime || "", isPdf = /pdf/.test(mime) || /\.pdf$/i.test(m.path), isImg = /^image\//.test(mime), isTxt = /^text\//.test(mime);
  var box = document.createElement("div"); box.className = "mdl";
  box.innerHTML = '<div class="card cl-viewer" style="max-width:1000px" oncontextmenu="return false"><div class="row" style="justify-content:space-between;gap:10px;margin-bottom:10px"><h3 style="margin:0">' + e(m.title) + '</h3><button class="cl-b" data-x="1">✕</button></div><div id="mvb"><p class="sub">' + e(t("loading")) + '</p></div></div>';
  document.body.appendChild(box);
  box.onclick = function (ev) { if (ev.target === box || (ev.target.dataset && ev.target.dataset.x)) box.remove(); };
  if (!isPdf && !isImg && !isTxt) { $("mvb").innerHTML = '<p>' + e(t("noPreview")) + '</p>'; return; }
  sb.storage.from("materials").download(m.path).then(function (r) {
    if (r.error) return fail($("mvb"), r.error);
    var url = URL.createObjectURL(r.data), b = $("mvb");
    if (!b) return;
    if (isImg) b.innerHTML = '<img alt="" draggable="false" src="' + url + '">';
    else if (isTxt) r.data.text().then(function (s) { b.innerHTML = '<pre style="white-space:pre-wrap;max-height:75vh;overflow:auto">' + e(s) + '</pre>'; });
    else b.innerHTML = '<iframe title="' + e(m.title) + '" src="' + url + (m.allow_download || isAdmin() || m.uploaded_by === ME.id ? "" : "#toolbar=0&navpanes=0") + '"></iframe>';
  });
}

/* ---------- мои предметы ---------- */
function subjV() {
  var v = $("clv"), q = allRows(function () { return sb.from("subjects").select("*").order("name").order("id"); });
  q.then(function (r) {
    var ss = (r.data || []).filter(function (s) { return isAdmin() || mySubj(s); });
    if (!ss.length) { v.innerHTML = '<div class="card"><p>' + e(t("noSubj")) + '</p></div>'; return; }
    if (!SUBJ || !ss.some(function (s) { return s.id === SUBJ; })) SUBJ = ss[0].id;
    v.innerHTML = '<div class="ctl"><label>' + e(t("subject")) + '<select id="ssel">' + ss.map(function (s) { return '<option value="' + s.id + '"' + (s.id === SUBJ ? " selected" : "") + '>' + e(s.name) + ' · ' + e(s.grp || deptName(s.dept)) + '</option>'; }).join("") + '</select></label></div><div id="sbody"></div>';
    $("ssel").onchange = function () { SUBJ = +this.value; subjBody(ss.filter(function (s) { return s.id === SUBJ; })[0]); };
    subjBody(ss.filter(function (s) { return s.id === SUBJ; })[0]);
  });
}
function subjBody(s) {
  var b = $("sbody");
  b.innerHTML = '<form class="card cl-f" id="fsy"><h3>' + e(t("syl")) + '</h3><textarea name="y" maxlength="20000" style="min-height:160px">' + e(s.syllabus) + '</textarea><button class="btn2">' + e(t("save")) + '</button><p class="cl-msg" id="msy"></p></form>' +
    '<h2>' + e(t("studs")) + '</h2><div class="card"><div class="cl-f"><div class="row" style="gap:8px"><input class="cl-in" id="sgf" placeholder="' + e(t("grF")) + '" style="flex:1 1 140px"><select class="cl-in" id="sadd" style="flex:3 1 220px"></select><button class="cl-b pri" id="badd">' + e(t("addSt")) + '</button></div></div><div id="slst" style="margin-top:10px"></div></div>' +
    '<h2>' + e(t("grades")) + '</h2><p class="sub">' + e(t("grHint")) + '</p><div class="row" style="gap:8px;margin-bottom:10px"><input type="date" class="cl-in" id="wkd" value="' + today() + '" style="width:auto"><button class="cl-b pri" id="bwk">' + e(t("day")) + '</button><button class="cl-b" id="bved">⬇ ' + e(t("vedBtn")) + '</button><button class="cl-b" id="blg">🕘 ' + e(t("logBtnS")) + '</button></div><div class="row" style="gap:8px;margin:-2px 0 10px"><select class="cl-in" id="wks" style="width:auto"></select><button class="cl-b pri" id="blj">📋 ' + e(t("ljBtn")) + '</button></div><p class="sub" id="semi"></p><div class="jt cl-tbl" id="gtbl"></div>';
  $("fsy").onsubmit = function (ev) {
    ev.preventDefault();
    sb.from("subjects").update({ syllabus: ev.target.y.value }).eq("id", s.id).then(function (r) { r.error ? fail($("msy"), r.error) : (s.syllabus = ev.target.y.value, msg($("msy"), t("saved"))); });
  };
  var EXTRA = [];
  function load() {
    Promise.all([
      sb.from("enrollments").select("student_id, profiles(id, full_name, login, grp)").eq("subject_id", s.id),
      allRows(function () { return sb.from("grades").select("*").eq("subject_id", s.id).order("student_id").order("kind").order("day"); }),
      allRows(function () { return sb.from("profiles").select("*").eq("role", "student").order("full_name").order("id"); }),
      allRows(function () { return sb.from("mf_attendance").select("student_id, status").eq("subject_id", s.id).order("student_id").order("day").order("slot"); })
    ]).then(function (rs) {
      var AB = {}; (rs[3].data || []).forEach(function (x) { if (x.status === "a") AB[x.student_id] = (AB[x.student_id] || 0) + 1; });
      var en = (rs[0].data || []).map(function (x) { return x.profiles; }).filter(Boolean).sort(function (a, b) { return (a.full_name || "").localeCompare(b.full_name || ""); });
      var gr = rs[1].data || [], studs = (rs[2].data || []).filter(live), inIds = {};
      en.forEach(function (p) { inIds[p.id] = 1; });
      function fillAdd() {
        var f = ($("sgf").value || "").trim().toLowerCase();
        $("sadd").innerHTML = studs.filter(function (p) { return !inIds[p.id] && (!f || (p.grp || "").toLowerCase().indexOf(f) > -1 || (p.full_name || "").toLowerCase().indexOf(f) > -1); })
          .map(function (p) { return '<option value="' + p.id + '">' + e(p.full_name || p.login) + (p.grp ? ' · ' + e(p.grp) : '') + '</option>'; }).join("");
      }
      fillAdd(); $("sgf").oninput = fillAdd;
      $("badd").onclick = function () { var id = $("sadd").value; if (id) sb.from("enrollments").insert({ subject_id: s.id, student_id: id }).then(load); };
      $("slst").innerHTML = en.length ? en.map(function (p) { return '<div class="row" style="justify-content:space-between;gap:8px;padding:6px 0;border-top:1px solid var(--line)"><span>' + e(p.full_name || p.login) + (p.grp ? ' <small class="sub">· ' + e(p.grp) + '</small>' : '') + '</span><button class="cl-b dng" data-un="' + p.id + '">✕</button></div>'; }).join("") : '<p class="sub">' + e(t("empty")) + '</p>';
      $("slst").onclick = function (ev) { var id = ev.target.dataset && ev.target.dataset.un; if (id && confirm(t("delQ"))) sb.from("enrollments").delete().eq("subject_id", s.id).eq("student_id", id).then(load); };
      var G = {}, days = {};
      gr.forEach(function (g) { G[g.student_id + "|" + g.kind + "|" + g.day] = +g.value; if (g.kind === "w") days[g.day] = 1; });
      EXTRA.forEach(function (d) { days[d] = 1; });
      var dl = Object.keys(days).sort(), si = semInfo();
      var d1 = si ? dl.filter(function (d) { return d < si.r1; }) : dl, d2 = si ? dl.filter(function (d) { return d >= si.r1; }) : [];
      $("semi").textContent = si ? t("semHint").replace("%1", fdate(si.r1)).replace("%2", fdate(si.r2)) : (isAdmin() ? t("semNone") : "");
      function cell(sid, kind, day, max) {
        var k = sid + "|" + kind + "|" + day, v = G[k], lk = isAdmin() ? null : opensOf(kind);
        return '<td><input type="number" min="0" max="' + max + '" step="0.5" inputmode="decimal" data-g="' + k + '" value="' + (v != null ? v : "") + '"' +
          (lk ? ' disabled class="lk" title="' + e(t("opensOn").replace("%", fdate(lk))) + '"' : '') + '></td>';
      }
      function dh(arr) { return arr.map(function (d) { return '<th>' + fdate(d).slice(0, 5) + '</th>'; }).join(""); }
      var head = si
        ? '<tr><th class="nm" rowspan="2">' + e(t("st")) + '</th><th class="grp" colspan="' + (d1.length + 1) + '">' + e(t("p1")) + '</th><th class="grp" colspan="' + (d2.length + 1) + '">' + e(t("p2")) + '</th><th rowspan="2">' + e(t("ex")) + '</th><th rowspan="2" title="' + e(t("rxHint")) + '">' + e(t("rxS")) + '</th><th rowspan="2">' + e(t("tot")) + '</th><th rowspan="2">' + e(t("markL")) + '</th><th rowspan="2" title="' + e(t("dAbs")) + '">' + e(t("abS")) + '</th></tr>' +
          '<tr>' + dh(d1) + '<th>' + e(t("r1")) + '</th>' + dh(d2) + '<th>' + e(t("r2")) + '</th></tr>'
        : '<tr><th class="nm">' + e(t("st")) + '</th>' + dh(d1) + '<th>' + e(t("r1")) + '</th><th>' + e(t("r2")) + '</th><th>' + e(t("ex")) + '</th><th title="' + e(t("rxHint")) + '">' + e(t("rxS")) + '</th><th>' + e(t("tot")) + '</th><th>' + e(t("markL")) + '</th><th title="' + e(t("dAbs")) + '">' + e(t("abS")) + '</th></tr>';
      function dc(sid, arr) { return arr.map(function (d) { return cell(sid, "w", d, 10); }).join(""); }
      $("bved").onclick = function () {
        var rows = [[t("vedT")], [t("subject"), s.name], s.grp ? [t("grp"), s.grp] : [], [t("teacher"), (s.teachers && s.teachers.length ? s.teachers.join(", ") : (ME.full_name || ""))], [t("dateL"), fdate(today())], []];
        var hd = ["№", t("fio")].concat(d1.map(fdate), si ? [t("r1")] : [], d2.map(fdate), si ? [t("r2")] : [t("r1"), t("r2")], [t("ex"), t("rx"), t("tot"), t("markL"), t("dAbs")]);
        rows.push(hd);
        en.forEach(function (p, i) {
          function v(kind, day) { var x = G[p.id + "|" + kind + "|" + day]; return x == null ? "" : x; }
          var o = { r1: G[p.id + "|r1|2000-01-01"], r2: G[p.id + "|r2|2000-01-01"], ex: G[p.id + "|ex|2000-01-01"], rx: G[p.id + "|rx|2000-01-01"] };
          rows.push([i + 1, p.full_name || p.login].concat(d1.map(function (d) { return v("w", d); }), si ? [v("r1", "2000-01-01")] : [], d2.map(function (d) { return v("w", d); }),
            si ? [v("r2", "2000-01-01")] : [v("r1", "2000-01-01"), v("r2", "2000-01-01")], [v("ex", "2000-01-01"), v("rx", "2000-01-01"), total(o), mark(o), AB[p.id] || 0]));
        });
        csvDl(rows, "vedomost-" + fileSafe(s.name) + (s.grp ? "-" + fileSafe(s.grp) : "") + ".csv");
      };
      $("gtbl").innerHTML = en.length ? '<table>' + head +
        en.map(function (p) {
          var o = { r1: G[p.id + "|r1|2000-01-01"], r2: G[p.id + "|r2|2000-01-01"], ex: G[p.id + "|ex|2000-01-01"], rx: G[p.id + "|rx|2000-01-01"] };
          return '<tr><td class="nm">' + e(p.full_name || p.login) + '</td>' + dc(p.id, d1) + cell(p.id, "r1", "2000-01-01", 100) + dc(p.id, d2) + cell(p.id, "r2", "2000-01-01", 100) + cell(p.id, "ex", "2000-01-01", 100) + cell(p.id, "rx", "2000-01-01", 100) + '<td class="res" data-tot="' + p.id + '">' + total(o) + '</td><td class="res" data-mk="' + p.id + '">' + mark(o) + '</td><td class="res">' + (AB[p.id] || "") + '</td></tr>';
        }).join("") + '</table>' : '<p class="sub" style="padding:12px">' + e(t("empty")) + '</p>';
      $("gtbl").onchange = function (ev) {
        var el = ev.target, k = el.dataset && el.dataset.g; if (!k) return;
        var a = k.split("|"), raw = el.value.trim(), val = raw === "" ? null : +raw, max = a[1] === "w" ? 10 : 100;
        el.className = "";
        if (val != null && (isNaN(val) || val < 0 || val > max)) { el.className = "er"; return; }
        var row = { subject_id: s.id, student_id: a[0], kind: a[1], day: a[2] };
        var p = val == null ? sb.from("grades").delete().match(row) : sb.from("grades").upsert(Object.assign({ value: val }, row));
        p.then(function (r) {
          if (r.error) { el.className = "er"; el.title = r.error.message; return; }
          el.className = "sv"; if (val == null) delete G[k]; else G[k] = val;
          var td = document.querySelector('[data-tot="' + a[0] + '"]'), tm = document.querySelector('[data-mk="' + a[0] + '"]'), oo = { r1: G[a[0] + "|r1|2000-01-01"], r2: G[a[0] + "|r2|2000-01-01"], ex: G[a[0] + "|ex|2000-01-01"], rx: G[a[0] + "|rx|2000-01-01"] };
          if (td) td.textContent = total(oo);
          if (tm) tm.textContent = mark(oo);
        });
      };
    });
  }
  function slotsFor() { var ls = lessonSlots(s, dowOf($("wkd").value || today())); $("wks").innerHTML = slotOpts(ls.length ? ls[0] : 0); }
  $("wkd").addEventListener("change", slotsFor); slotsFor();
  $("blj").onclick = function () { lessonDlg(s, $("wkd").value || today(), +$("wks").value, load); };
  $("blg").onclick = function () { loadPeople().then(function () { gradeLogDlg(s.id, s.name + (s.grp ? " · " + s.grp : "")); }); };
  $("bwk").onclick = function () { var d = $("wkd").value; if (d && EXTRA.indexOf(d) < 0) { EXTRA.push(d); load(); } };
  load();
}

/* ---------- чат ---------- */
var PEOPLE = {}, URLS = {}, REC = null;
var MAXF = 50 * 1024 * 1024, MAXV = 20 * 1024 * 1024; // видео — до 20 МБ, чтобы не забить 1 ГБ хранилища
function kindOf(type) { type = type || ""; return /^image\//.test(type) ? "image" : /^video\//.test(type) ? "video" : /^audio\//.test(type) ? "audio" : "file"; }
function isLabel(b) { var l = [S.ru.lbl, S.tj.lbl]; return l.some(function (x) { return Object.keys(x).some(function (k) { return x[k] === b; }); }); }
function extOf(name, type) {
  var m = /\.([a-z0-9]{1,5})$/i.exec(name || ""); if (m) return m[1].toLowerCase();
  var t2 = (type || "").split(";")[0]; return { "audio/webm": "webm", "audio/mp4": "m4a", "audio/ogg": "ogg", "image/jpeg": "jpg", "image/png": "png", "video/mp4": "mp4", "video/quicktime": "mov", "video/webm": "webm" }[t2] || "bin";
}
// большие фото с телефона уменьшаем до 1600 px, чтобы быстрее отправлялись
function shrink(file) {
  if (!/^image\/(jpeg|png|webp|heic|heif)$/i.test(file.type) || file.size < 700 * 1024) return Promise.resolve(file);
  return new Promise(function (res) {
    var img = new Image(), u = URL.createObjectURL(file);
    img.onload = function () {
      var k = Math.min(1, 1600 / Math.max(img.width, img.height)), c = document.createElement("canvas");
      c.width = Math.round(img.width * k); c.height = Math.round(img.height * k);
      c.getContext("2d").drawImage(img, 0, 0, c.width, c.height); URL.revokeObjectURL(u);
      c.toBlob(function (b) { res(b && b.size < file.size ? new File([b], (file.name || "photo").replace(/\.[^.]+$/, "") + ".jpg", { type: "image/jpeg" }) : file); }, "image/jpeg", 0.85);
    };
    img.onerror = function () { URL.revokeObjectURL(u); res(file); };
    img.src = u;
  });
}
function signUrls(paths) {
  var now = Date.now(), need = paths.filter(function (p) { return !URLS[p] || URLS[p].exp < now; });
  if (!need.length) return Promise.resolve();
  return sb.storage.from("chat").createSignedUrls(need, 6 * 3600).then(function (r) {
    (r.data || []).forEach(function (x) { if (x.signedUrl && x.path) URLS[x.path] = { url: x.signedUrl, exp: now + 5.5 * 3600 * 1000 }; });
  }, function () {});
}
function stopRec(send) {
  var R = REC; if (!R) return; REC = null; R.send = send;
  clearInterval(R.timer);
  try { if (R.mr.state !== "inactive") R.mr.stop(); else R.done(); } catch (x) { R.done(); }
}
function chatV() {
  var v = $("clv");
  if (REC) stopRec(false);
  Promise.all([sb.from("rooms").select("*").order("is_general", { ascending: false }).order("created_at"), allRows(function () { return sb.from("profiles").select("*").neq("role", "pending").order("full_name").order("id"); })]).then(function (rs) {
    var rooms = rs[0].data || [], ppl = (rs[1].data || []).filter(live);
    PEOPLE = {}; (rs[1].data || []).forEach(function (p) { PEOPLE[p.id] = p; });
    if (!ROOM || !rooms.some(function (r) { return r.id === ROOM; })) ROOM = rooms.length ? rooms[0].id : null;
    v.innerHTML = '<div class="cl-chat"><div class="cl-rooms">' + rooms.map(function (r) { return '<button class="cl-room' + (r.id === ROOM ? " on" : "") + '" data-r="' + r.id + '">' + (r.is_general ? "🌐 " : "👥 ") + e(r.name) + '</button>'; }).join("") +
      '<button class="cl-b pri" id="bng">+ ' + e(t("newGrp")) + '</button></div><div><div id="rtools" class="cl-act" style="margin:0 0 8px"></div><div class="card cl-msgs"><div class="cl-ml" id="ml"></div>' +
      '<div class="cl-st" id="cst" hidden></div><form class="cl-send" id="fms">' +
      '<button type="button" class="cl-ib" id="batt" title="' + e(t("attach")) + '" aria-label="' + e(t("attach")) + '">📎</button>' +
      '<input type="file" id="ffile" accept="image/*,video/*" hidden>' +
      '<textarea class="cl-in" name="b" maxlength="2000" placeholder="' + e(t("msgPh")) + '"></textarea>' +
      '<button type="button" class="cl-ib" id="bmic" title="' + e(t("voice")) + '" aria-label="' + e(t("voice")) + '">🎤</button>' +
      '<button class="btn2" style="margin:0" id="bsend">' + e(t("send")) + '</button></form></div></div></div>';
    v.querySelector(".cl-rooms").onclick = function (ev) {
      var id = ev.target.dataset && ev.target.dataset.r;
      if (id) { ROOM = +id; chatV(); } else if (ev.target.id === "bng") groupDlg(null, ppl);
    };
    var room = rooms.filter(function (r) { return r.id === ROOM; })[0];
    if (!room) { $("fms").style.display = "none"; return; }
    var own = isAdmin() || room.created_by === ME.id;
    $("rtools").innerHTML = (!room.is_general && own ? '<button class="cl-b" data-t="m">' + e(t("members")) + '</button>' : '') + (own ? '<button class="cl-b" data-t="n">' + e(t("rename")) + '</button>' : '') +
      (!room.is_general && own ? '<button class="cl-b dng" data-t="d">' + e(t("delGrp")) + '</button>' : '') + (!room.is_general && !own ? '<button class="cl-b dng" data-t="l">' + e(t("leave")) + '</button>' : '');
    $("rtools").onclick = function (ev) {
      var a = ev.target.dataset && ev.target.dataset.t; if (!a) return;
      if (a === "m") groupDlg(room, ppl);
      if (a === "n") { var n = prompt(t("grpName"), room.name); if (n && n.trim()) sb.from("rooms").update({ name: n.trim().slice(0, 80) }).eq("id", room.id).then(chatV); }
      if (a === "d" && confirm(t("delQ"))) sb.from("rooms").delete().eq("id", room.id).then(function () { ROOM = null; chatV(); });
      if (a === "l" && confirm(t("leave") + "?")) sb.from("room_members").delete().eq("room_id", room.id).eq("user_id", ME.id).then(function () { ROOM = null; chatV(); });
    };
    var MS = [], RID = ROOM;
    function media(m) {
      if (!m.file_path) return "";
      var u = URLS[m.file_path] && URLS[m.file_path].url, k = kindOf(m.file_type);
      if (!u) return '<span class="sub">' + e(t("lbl")[k]) + '…</span>';
      if (k === "image") return '<img src="' + e(u) + '" alt="" loading="lazy" data-big="1">';
      if (k === "video") return '<video src="' + e(u) + '" controls playsinline preload="metadata"></video>';
      if (k === "audio") return '<audio src="' + e(u) + '" controls preload="metadata"></audio>';
      return '<a href="' + e(u) + '" target="_blank" rel="noopener">' + e(m.file_name || t("lbl").file) + '</a>';
    }
    function one(m) {
      var me = m.user_id === ME.id, p = PEOPLE[m.user_id], can = me || isAdmin();
      var body = m.file_path && isLabel(m.body) ? "" : e(m.body);
      return '<div class="cl-m' + (me ? " me" : "") + '" data-id="' + m.id + '"><div class="who">' + e(p ? (p.full_name || p.login) : "—") + ' · ' + ftime(m.created_at) + (m.edited_at ? ' · ' + e(t("edited")) : '') +
        (can ? (m.file_path ? '' : '<button data-me="' + m.id + '" title="' + e(t("edit")) + '">✎</button>') + '<button data-md="' + m.id + '" title="' + e(t("del")) + '">🗑</button>' : '') + '</div><div class="bb">' + media(m) + body + '</div></div>';
    }
    // перерисовываем только изменившиеся сообщения, чтобы не прерывать играющее видео или голосовое
    function draw() {
      var ml = $("ml"); if (!ml || RID !== ROOM) return;
      var atBottom = ml.scrollHeight - ml.scrollTop - ml.clientHeight < 80;
      if (!MS.length) { ml.innerHTML = '<p class="sub">' + e(t("empty")) + '</p>'; return; }
      var old = {};
      [].forEach.call(ml.children, function (n) { if (n.dataset && n.dataset.id) old[n.dataset.id] = n; else n.remove(); });
      var ref = ml.firstChild;
      MS.forEach(function (m) {
        var sig = [m.body, m.edited_at, m.file_path && URLS[m.file_path] ? 1 : 0].join("|"), n = old[m.id];
        if (!n || n.dataset.sig !== sig) { var d = document.createElement("div"); d.innerHTML = one(m); n = d.firstChild; n.dataset.sig = sig; }
        if (n !== ref) ml.insertBefore(n, ref); else ref = ref.nextSibling;
      });
      while (ref) { var nx = ref.nextSibling; ml.removeChild(ref); ref = nx; }
      if (atBottom) ml.scrollTop = ml.scrollHeight;
    }
    var first = true;
    function load() {
      sb.from("messages").select("*").eq("room_id", RID).order("id", { ascending: false }).limit(150).then(function (r) {
        if (RID !== ROOM) return;
        MS = (r.data || []).reverse();
        var paths = MS.filter(function (m) { return m.file_path; }).map(function (m) { return m.file_path; });
        draw();
        if (first) { first = false; var ml = $("ml"); if (ml) ml.scrollTop = ml.scrollHeight; }
        if (paths.length) signUrls(paths).then(draw);
      });
    }
    var ml0 = $("ml");
    // когда картинка догрузилась — остаёмся внизу ленты
    ml0.addEventListener("load", function (ev) { if (ev.target.tagName === "IMG" && ml0.scrollHeight - ml0.scrollTop - ml0.clientHeight < ev.target.clientHeight + 120) ml0.scrollTop = ml0.scrollHeight; }, true);
    ml0.onclick = function (ev) {
      var d = ev.target.dataset || {};
      if (d.big) { var bx = document.createElement("div"); bx.className = "cl-big"; bx.innerHTML = '<img src="' + e(ev.target.src) + '" alt="">'; bx.onclick = function () { bx.remove(); }; document.body.appendChild(bx); return; }
      if (d.md && confirm(t("delQ"))) {
        var mm = MS.filter(function (x) { return x.id === +d.md; })[0];
        sb.from("messages").delete().eq("id", +d.md).then(function (r) {
          if (!r.error && mm && mm.file_path) sb.storage.from("chat").remove([mm.file_path]);
          load();
        });
      }
      if (d.me) { var m = MS.filter(function (x) { return x.id === +d.me; })[0], n = m && prompt(t("edit"), m.body); if (n && n.trim()) sb.from("messages").update({ body: n.trim().slice(0, 2000) }).eq("id", m.id).then(load); }
    };
    var f = $("fms"), st = $("cst");
    function status(txt, bad) { st.hidden = !txt; st.textContent = txt || ""; st.style.color = bad ? "#be123c" : ""; }
    f.onsubmit = function (ev) {
      ev.preventDefault(); var b = f.b.value.trim(); if (!b) return;
      f.b.value = "";
      sb.from("messages").insert({ room_id: RID, body: b }).then(function (r) { if (r.error) { f.b.value = b; status(errText(r.error), true); } else { status(""); load(); } });
    };
    f.b.onkeydown = function (ev) { if (ev.key === "Enter" && !ev.shiftKey) { ev.preventDefault(); f.requestSubmit ? f.requestSubmit() : f.onsubmit(ev); } };
    // отправка файла: фото, видео или голосовое
    function sendFile(file, kind) {
      if (!file) return;
      if (file.size > MAXF) return status(t("maxSize"), true);
      if (kind === "video" && file.size > MAXV) return status(t("vidMax"), true);
      var cap = f.b.value.trim();
      status(t("sending"));
      [$("batt"), $("bmic"), $("bsend")].forEach(function (x) { x.disabled = true; });
      var done = function () { [$("batt"), $("bmic"), $("bsend")].forEach(function (x) { if (x) x.disabled = false; }); };
      (kind === "image" ? shrink(file) : Promise.resolve(file)).then(function (fl) {
        var type = (fl.type || "application/octet-stream").split(";")[0], k = kind || kindOf(type);
        var path = RID + "/" + ME.id + "/" + Date.now() + "-" + Math.random().toString(36).slice(2, 8) + "." + extOf(fl.name, type);
        return sb.storage.from("chat").upload(path, fl, { contentType: type, upsert: false }).then(function (r) {
          if (r.error) throw r.error;
          return sb.from("messages").insert({ room_id: RID, body: cap || t("lbl")[k], file_path: path, file_type: type, file_name: (fl.name || "").slice(0, 200) || null });
        }).then(function (r) {
          if (r.error) { sb.storage.from("chat").remove([path]); throw r.error; }
          if (cap && f.b.value.trim() === cap) f.b.value = "";
          status(""); done(); load();
        });
      }).catch(function (err) { done(); status(errText(err), true); });
    }
    $("batt").onclick = function () { $("ffile").click(); };
    $("ffile").onchange = function () { var fl = this.files && this.files[0]; this.value = ""; if (fl) sendFile(fl, kindOf(fl.type)); };
    $("bmic").onclick = function () {
      if (REC) return stopRec(true);
      if (!window.MediaRecorder || !navigator.mediaDevices || !navigator.mediaDevices.getUserMedia) return status(t("noRec"), true);
      navigator.mediaDevices.getUserMedia({ audio: true }).then(function (stream) {
        var types = ["audio/mp4", "audio/webm;codecs=opus", "audio/webm", "audio/ogg;codecs=opus"], mt = "";
        for (var i = 0; i < types.length; i++) if (MediaRecorder.isTypeSupported && MediaRecorder.isTypeSupported(types[i])) { mt = types[i]; break; }
        var mr = mt ? new MediaRecorder(stream, { mimeType: mt }) : new MediaRecorder(stream), chunks = [], t0 = Date.now(), btn = $("bmic");
        var R = { mr: mr, send: false };
        R.done = function () {
          stream.getTracks().forEach(function (tr) { tr.stop(); });
          var b2 = $("bmic"); if (b2) { b2.classList.remove("on"); b2.textContent = "🎤"; }
          var c2 = $("bcan"); if (c2) c2.remove();
          if (!R.send || !chunks.length || RID !== ROOM || !$("fms")) { status(""); return; }
          var type = (mr.mimeType || mt || "audio/webm").split(";")[0];
          sendFile(new File([new Blob(chunks, { type: type })], "voice." + extOf("", type), { type: type }), "audio");
        };
        mr.ondataavailable = function (ev2) { if (ev2.data && ev2.data.size) chunks.push(ev2.data); };
        mr.onstop = function () { R.done(); };
        mr.start(1000); REC = R;
        btn.classList.add("on"); btn.textContent = "⏹";
        btn.insertAdjacentHTML("beforebegin", '<button type="button" class="cl-ib" id="bcan" title="' + e(t("cancel")) + '">✕</button>');
        $("bcan").onclick = function () { stopRec(false); };
        var tick = function () { var sec = Math.floor((Date.now() - t0) / 1000); status("🔴 " + t("rec") + " " + Math.floor(sec / 60) + ":" + ("0" + sec % 60).slice(-2) + " — ⏹ " + t("send")); if (sec >= 300) stopRec(true); };
        tick(); R.timer = setInterval(tick, 500);
      }, function () { status(t("noMic"), true); });
    };
    if (CH) sb.removeChannel(CH);
    CH = sb.channel("room-" + RID).on("postgres_changes", { event: "*", schema: "public", table: "messages", filter: "room_id=eq." + RID }, load).subscribe();
    load();
  });
}
function groupDlg(room, ppl) {
  var box = document.createElement("div"); box.className = "mdl";
  var memQ = room ? sb.from("room_members").select("user_id").eq("room_id", room.id) : Promise.resolve({ data: [] });
  memQ.then(function (r) {
    var cur = {}; (r.data || []).forEach(function (m) { cur[m.user_id] = 1; });
    box.innerHTML = '<form class="card cl-f"><h3>' + e(room ? t("members") + " · " + room.name : t("newGrp")) + '</h3>' + (room ? '' : '<input name="n" maxlength="80" placeholder="' + e(t("grpName")) + '" required>') +
      '<input class="cl-in" id="gps" placeholder="' + e(t("search")) + '"><div class="cl-pick" id="gpl">' + ppl.filter(function (p) { return p.id !== ME.id; }).map(function (p) {
        return '<label data-s="' + e(((p.full_name || "") + " " + p.login + " " + (p.grp || "")).toLowerCase()) + '"><input type="checkbox" value="' + p.id + '"' + (cur[p.id] ? " checked" : "") + '>' + e(p.full_name || p.login) + ' <small class="sub">' + e(t("role")[p.role]) + (p.grp ? ' · ' + e(p.grp) : '') + '</small></label>';
      }).join("") + '</div><div class="cl-act"><button class="btn2" style="margin:0">' + e(room ? t("save") : t("create")) + '</button><button type="button" class="cl-b" data-x="1">✕</button></div><p class="cl-msg" id="mgp"></p></form>';
    document.body.appendChild(box);
    $("gps").oninput = function () { var q = this.value.trim().toLowerCase(); [].forEach.call($("gpl").children, function (l) { l.style.display = !q || l.dataset.s.indexOf(q) > -1 ? "" : "none"; }); };
    box.onclick = function (ev) { if (ev.target === box || (ev.target.dataset && ev.target.dataset.x)) box.remove(); };
    box.querySelector("form").onsubmit = function (ev) {
      ev.preventDefault();
      var sel = [].map.call(box.querySelectorAll("#gpl input:checked"), function (i) { return i.value; });
      var p = room ? Promise.resolve({ data: room }) : sb.from("rooms").insert({ name: ev.target.n.value.trim() }).select().single();
      p.then(function (r) {
        if (r.error) throw r.error;
        var rid = r.data.id, add = sel.filter(function (id) { return !cur[id]; }), rem = Object.keys(cur).filter(function (id) { return sel.indexOf(id) < 0; });
        var jobs = [];
        if (add.length) jobs.push(sb.from("room_members").insert(add.map(function (id) { return { room_id: rid, user_id: id }; })));
        if (rem.length) jobs.push(sb.from("room_members").delete().eq("room_id", rid).in("user_id", rem));
        return Promise.all(jobs).then(function () { ROOM = rid; box.remove(); chatV(); });
      }).catch(function (err) { fail($("mgp"), err); });
    };
  });
}

/* ---------- расписание → группы и предметы ---------- */
// Электронное расписание сайта лежит в глобальной переменной SC (группы, специальности, занятия).
function SCH() { return window.SC && Array.isArray(window.SC.groups) && Array.isArray(window.SC.lessons) ? window.SC : null; }
function gkey(g) { return String(g || "").toLowerCase().replace(/\(.*?\)/g, "").replace(/[\s.]/g, ""); }
function schedGroup(g) {
  var sc = SCH(); if (!sc || !g) return null;
  var ex = sc.groups.filter(function (x) { return x.id === g; })[0]; if (ex) return ex;
  var m = sc.groups.filter(function (x) { return gkey(x.id) === gkey(g); });
  return m.length === 1 ? m[0] : null;
}
var SPEC_CODE = { "Математика": "1-02 05 01", "Информатика": "1-02 05 05", "Математикаи амалӣ": "1-31 03 03-02", "Мат. физика": "1-02 05 03-01" };
function specFor(schedSpec) {
  var c = SPEC_CODE[schedSpec]; if (!c) return "";
  return specList().filter(function (x) { return x === c || x.indexOf(c + " ") === 0; })[0] || "";
}
function nkey(n) { return String(n || "").toLowerCase().replace(/ё/g, "е").replace(/[^a-zа-яӣӯқғҳҷ0-9]+/g, ""); }
function tkey(name) {
  var w = String(name || "").replace(/ё/g, "е").replace(/\./g, ". ").split(/\s+/).filter(Boolean);
  if (!w.length) return "";
  return w[0].toLowerCase().replace(/[^a-zа-яӣӯқғҳҷ-]/g, "") + "|" + (w[1] || "").charAt(0).toLowerCase();
}
// предметы группы по расписанию: [{name, teachers:[...]}]; почти одинаковые названия сливаются
function groupSubjects(gid) {
  var sc = SCH(); if (!sc) return [];
  var m = {};
  sc.lessons.forEach(function (l) {
    if (!l || !l.n || !l.y || !Array.isArray(l.g) || l.g.indexOf(gid) < 0) return;
    var k = nkey(l.n); if (!k) return;
    var o = m[k] || (m[k] = { name: String(l.n).trim(), teachers: [] });
    if (String(l.n).trim().length > o.name.length) o.name = String(l.n).trim();
    splitTeachers(l.t).forEach(function (x) { if (o.teachers.indexOf(x) < 0) o.teachers.push(x); });
  });
  var keys = Object.keys(m).sort(function (a, b) { return a.length - b.length; });
  keys.forEach(function (k) {
    if (k.length < 8 || !m[k]) return;
    var big = keys.filter(function (k2) { return k2 !== k && k2.length > k.length && m[k2] && k2.indexOf(k) === 0; })[0];
    if (big) { m[k].teachers.forEach(function (x) { if (m[big].teachers.indexOf(x) < 0) m[big].teachers.push(x); }); delete m[k]; }
  });
  return Object.keys(m).map(function (k) { return m[k]; }).sort(function (a, b) { return a.name.localeCompare(b.name); });
}
// «Иноятов С., Маҳмудҷонова М.» и даже «Иноятов С. Маҳмудҷонова М.» → два имени
function splitTeachers(t) {
  var s = String(t || ""), m = s.match(/[^\s.,;]+\s+[^\s.,;]{1,2}\./g);
  return (m && m.length ? m : s.split(/\s*[,;]\s*/)).map(function (x) { return x.replace(/\s+/g, " ").trim(); }).filter(Boolean);
}
function schedTeachers() {
  var sc = SCH(), seen = {}, out = [];
  if (!sc) return out;
  sc.lessons.forEach(function (l) { splitTeachers(l && l.t).forEach(function (n) { var k = tkey(n); if (k && !seen[k]) { seen[k] = 1; out.push(n); } }); });
  return out.sort(function (a, b) { return a.localeCompare(b, "ru"); });
}
// Аккаунты для всех преподавателей из расписания
function teachersDlg(existing) {
  var box = document.createElement("div"), ROWS = [], busy = false, info = "";
  box.className = "mdl";
  var used = {}, have = {};
  existing.forEach(function (u) { if (u.login) used[String(u.login).toLowerCase()] = 1; if (u.role === "teacher" || u.role === "admin") { var k = tkey(u.full_name); if (k) have[k] = 1; } });
  var names = schedTeachers(), fresh = names.filter(function (n) { return !have[tkey(n)]; });
  ROWS = fresh.map(function (n) { return { fio: n, login: makeLogin(n, used), pw: genPw(8), st: "", on: true }; });
  box.innerHTML = '<div class="card cl-f" style="max-width:600px;width:100%;max-height:92vh;overflow:auto" id="tad"></div>';
  document.body.appendChild(box);
  var c = box.querySelector("#tad");
  function okN() { return ROWS.filter(function (r) { return r.st === "ok"; }).length; }
  function table(done) {
    return '<div class="jt"><table><tr>' + (done ? '' : '<th><input type="checkbox" id="tall" checked></th>') + '<th>№</th><th class="nm">' + e(t("fio")) + '</th><th>' + e(t("lg")) + '</th><th>' + e(t("pw")) + '</th><th></th></tr>' +
      ROWS.map(function (r, i) {
        if (done && !r.on) return "";
        return '<tr>' + (done ? '' : '<td><input type="checkbox" data-i="' + i + '"' + (r.on ? " checked" : "") + '></td>') + '<td>' + (i + 1) + '</td><td class="nm l">' + e(r.fio) + '</td><td>' + e(r.login) + '</td><td><code>' + e(r.pw) + '</code></td><td>' +
          (r.st === "ok" ? "✓" : r.st ? '<span class="bad">⚠ ' + e(r.st) + '</span>' : "") + '</td></tr>';
      }).join("") + '</table></div>';
  }
  function draw(done) {
    var sel = ROWS.filter(function (r) { return r.on; }).length;
    c.innerHTML = '<h3>' + e(t("tchT")) + '</h3><p class="cl-note">' + e(t("tchInfo").replace("%1", names.length).replace("%2", names.length - fresh.length).replace("%3", fresh.length)) + '</p>' +
      (ROWS.length ? table(done) : '<p>' + e(t("tchNone")) + '</p>') +
      (done
        ? '<p class="cl-msg ' + (okN() === sel ? "ok" : "bad") + '">' + e(t("made").replace("%1", okN()).replace("%2", sel)) + '</p>' + (info ? '<p class="cl-note">' + e(info) + '</p>' : '') +
          '<div class="cl-act"><button type="button" class="cl-b pri" data-csv="1">⬇ ' + e(t("dlCsv")) + '</button><button type="button" class="cl-b" data-cpa="1">' + e(t("copyAll")) + '</button>' +
          (okN() < sel ? '<button type="button" class="cl-b" data-go="1">' + e(t("retry")) + '</button>' : '') + '<button type="button" class="btn2" style="margin:0" data-x="1">' + e(t("done")) + '</button></div>'
        : '<p class="cl-msg" id="tm"></p><div class="cl-act">' + (ROWS.length ? '<button type="button" class="btn2" style="margin:0" data-go="1">' + e(t("createN").replace("%", sel)) + '</button>' : '') + '<button type="button" class="cl-b" data-x="1">' + e(t("close")) + '</button></div>');
  }
  function run() {
    if (busy) return; busy = true; box.dataset.ok = "1";
    var todo = ROWS.filter(function (r) { return r.on && r.st !== "ok"; }), i = 0;
    [].forEach.call(c.querySelectorAll("button,input"), function (b) { b.disabled = true; });
    (function next() {
      if (i >= todo.length) {
        var m2 = $("tm") || c.querySelector(".cl-msg"); if (m2) msg(m2, t("linking"));
        return Promise.all([allRows(function () { return sb.from("subjects").select("*").order("id"); }), allRows(function () { return sb.from("profiles").select("*").in("role", ["teacher", "admin"]).order("id"); })])
          .then(function (rs) { return linkTeachers(rs[0].data || [], rs[1].data || []); })
          .then(function (n) { info = t("linked").replace("%", n); }, function (err) { info = errText4(err); })
          .then(function () { busy = false; draw(true); });
      }
      var r = todo[i++], m = $("tm") || c.querySelector(".cl-msg");
      if (m) msg(m, t("made").replace("%1", okN()).replace("%2", ROWS.filter(function (x) { return x.on; }).length) + "…");
      createUser({ login: r.login, pw: r.pw, fio: r.fio, role: "teacher", dept: null, grp: "" })
        .then(function () { r.st = "ok"; }, function (err) { r.st = (err && err.message) || String(err); })
        .then(next);
    })();
  }
  function plain() { return ROWS.filter(function (r) { return r.st === "ok"; }).map(function (r, i) { return (i + 1) + ". " + r.fio + " — " + t("lg") + ": " + r.login + ", " + t("pw") + ": " + r.pw; }).join("\n") + "\n" + location.origin + location.pathname; }
  box.onchange = function (ev) {
    var el = ev.target;
    if (el.id === "tall") { ROWS.forEach(function (r) { r.on = el.checked; }); draw(false); }
    else if (el.dataset && el.dataset.i != null) { ROWS[+el.dataset.i].on = el.checked; var b = c.querySelector("[data-go]"); if (b) b.textContent = t("createN").replace("%", ROWS.filter(function (r) { return r.on; }).length); }
  };
  box.onclick = function (ev) {
    var b = ev.target.closest ? ev.target.closest("button") : null, d = b ? b.dataset : {};
    if ((ev.target === box || d.x) && !busy) { box.remove(); if (box.dataset.ok) adminV(); return; }
    if (!b || b.disabled) return;
    if (d.go) run();
    if (d.csv) csvDl([["№", t("fio"), t("lg"), t("pw"), t("site")]].concat(ROWS.filter(function (r) { return r.st === "ok"; }).map(function (r, i) { return [i + 1, r.fio, r.login, r.pw, location.origin + location.pathname]; })), "prepodavateli.csv");
    if (d.cpa && navigator.clipboard) navigator.clipboard.writeText(plain()).then(function () { b.textContent = t("copied"); }, function () {});
  };
  draw(false);
}
function teacherIndex(staff) {
  var ix = {};
  staff.filter(function (u) { return live(u) && (u.role === "teacher" || u.role === "admin"); }).forEach(function (u) {
    var k = tkey(u.full_name); if (k) (ix[k] = ix[k] || []).push(u);
  });
  return ix;
}
function matchTeachers(names, ix) {
  var ids = [];
  (names || []).forEach(function (n) { (ix[tkey(n)] || []).forEach(function (u) { if (ids.indexOf(u.id) < 0) ids.push(u.id); }); });
  return ids;
}
function mySubj(s) { return !!ME && (s.teacher_id === ME.id || (s.teacher_ids || []).indexOf(ME.id) > -1); }
function chunks(a, n) { var r = []; for (var i = 0; i < a.length; i += n) r.push(a.slice(i, i + n)); return r; }
function seq(items, fn) { return items.reduce(function (p, x) { return p.then(function () { return fn(x); }); }, Promise.resolve()); }
function must(r) { if (r && r.error) throw r.error; return r; }

// Создать недостающие предметы группы из расписания и записать на них всех студентов группы.
function syncGroup(grp, deptHint) {
  var sg = schedGroup(grp);
  if (!sg) return Promise.resolve({ noSched: true, created: 0, enrolled: 0, total: 0 });
  var list = groupSubjects(sg.id);
  return Promise.all([
    sb.from("subjects").select("*").eq("grp", grp),
    allRows(function () { return sb.from("profiles").select("*").in("role", ["teacher", "admin"]).order("id"); }),
    allRows(function () { return sb.from("profiles").select("*").eq("role", "student").eq("grp", grp).order("id"); })
  ]).then(function (rs) {
    rs.forEach(must);
    var have = {}, ix = teacherIndex(rs[1].data || []), studs = (rs[2].data || []).filter(live), all = (rs[0].data || []).slice();
    all.forEach(function (s) { have[nkey(s.name)] = 1; });
    var add = list.filter(function (x) { return !have[nkey(x.name)]; }).map(function (x) {
      var ids = matchTeachers(x.teachers, ix), t0 = ids.length ? (rs[1].data || []).filter(function (u) { return u.id === ids[0]; })[0] : null;
      return { name: x.name.slice(0, 200), grp: grp, dept: (t0 && t0.dept) || deptHint || 1, teachers: x.teachers, teacher_ids: ids, teacher_id: ids[0] || null, syllabus: "" };
    });
    return (add.length ? sb.from("subjects").insert(add).select() : Promise.resolve({ data: [] })).then(function (r) {
      must(r); all = all.concat(r.data || []);
      var sids = all.map(function (s) { return s.id; });
      if (!sids.length || !studs.length) return { created: add.length, enrolled: 0, total: all.length };
      return allRows(function () { return sb.from("enrollments").select("subject_id, student_id").in("subject_id", sids).order("subject_id").order("student_id"); }).then(function (r2) {
        must(r2);
        var got = {}; (r2.data || []).forEach(function (x) { got[x.subject_id + "|" + x.student_id] = 1; });
        var rows = [];
        sids.forEach(function (sid) { studs.forEach(function (p) { if (!got[sid + "|" + p.id]) rows.push({ subject_id: sid, student_id: p.id }); }); });
        return seq(chunks(rows, 500), function (c) { return sb.from("enrollments").insert(c).then(must); }).then(function () { return { created: add.length, enrolled: rows.length, total: all.length }; });
      });
    });
  });
}
// Привязать предметы к преподавателям по фамилии и инициалу (когда аккаунт преподавателя появился позже).
function linkTeachers(subjects, profiles) {
  var ix = teacherIndex(profiles), todo = [];
  subjects.forEach(function (s) {
    if (!s.teachers || !s.teachers.length) return;
    var ids = matchTeachers(s.teachers, ix), cur = s.teacher_ids || [];
    if (ids.some(function (id) { return cur.indexOf(id) < 0; })) {
      var nids = cur.concat(ids.filter(function (id) { return cur.indexOf(id) < 0; }));
      todo.push({ s: s, o: { teacher_ids: nids, teacher_id: s.teacher_id || nids[0] } });
    }
  });
  return seq(todo, function (x) { return sb.from("subjects").update(x.o).eq("id", x.s.id).then(function (r) { if (!r.error) Object.assign(x.s, x.o); }); }).then(function () { return todo.length; });
}

/* ---------- оценки и ведомости ---------- */
// шкала из калькулятора сайта: 91–100 «5», 76–90 «4», 51–75 «3», 45–50 Fx, ниже 45 F
function mark(o) {
  if (o.r1 == null || o.r2 == null || (o.ex == null && o.rx == null)) return "";
  var v = +total(o);
  return v >= 91 ? "5" : v >= 76 ? "4" : v >= 51 ? "3" : v >= 45 ? "Fx" : "F";
}
function fileSafe(x) { return (lat(x) || String(x || "")).replace(/[^\w.-]+/g, "-").replace(/-+/g, "-").replace(/^-|-$/g, "").slice(0, 40) || "list"; }
// ведомость группы: студенты × предметы, в ячейке «итог (оценка)»
function groupSheet(grp) {
  return Promise.all([
    sb.from("subjects").select("*").eq("grp", grp).order("name"),
    sb.from("profiles").select("*").eq("role", "student").eq("grp", grp).order("full_name")
  ]).then(function (rs) {
    rs.forEach(must);
    var ss = rs[0].data || [], st = (rs[1].data || []).filter(live);
    var ids = ss.map(function (s) { return s.id; });
    return (ids.length ? allRows(function () { return sb.from("grades").select("*").in("subject_id", ids).neq("kind", "w").order("subject_id").order("student_id").order("kind").order("day"); }) : Promise.resolve({ data: [] })).then(function (r) {
      must(r);
      var G = {}; (r.data || []).forEach(function (g) { if (g.kind !== "w") G[g.subject_id + "|" + g.student_id + "|" + g.kind] = +g.value; });
      var spec = (st[0] && st[0].spec) || "";
      var rows = [[t("vedGrp") + " " + grp], spec ? [t("spec"), spec] : [], [t("dateL"), fdate(today())], [],
        ["№", t("fio")].concat(ss.map(function (s) { return s.name; }))];
      st.forEach(function (p, i) {
        rows.push([i + 1, p.full_name || p.login].concat(ss.map(function (s) {
          var o = { r1: G[s.id + "|" + p.id + "|r1"], r2: G[s.id + "|" + p.id + "|r2"], ex: G[s.id + "|" + p.id + "|ex"], rx: G[s.id + "|" + p.id + "|rx"] }, tt = total(o), mk = mark(o);
          return tt === "—" ? "" : tt + (mk ? " (" + mk + ")" : "");
        })));
      });
      csvDl(rows, "vedomost-" + fileSafe(grp) + ".csv");
      return st.length;
    });
  });
}

/* ---------- резервные копии ---------- */
var BK_TABLES = ["profiles", "subjects", "enrollments", "grades", "mf_settings", "mf_credentials", "rooms", "room_members", "messages", "announcements", "materials", "mf_grade_log", "mf_attendance", "mf_exams", "mf_tests", "mf_test_attempts"];
var BK_ORDER = { profiles: ["id"], subjects: ["id"], enrollments: ["subject_id", "student_id"], grades: ["subject_id", "student_id", "kind", "day"], mf_settings: ["key"], mf_credentials: ["user_id"], rooms: ["id"], room_members: ["room_id", "user_id"], messages: ["id"], announcements: ["id"], materials: ["id"], mf_grade_log: ["id"], mf_attendance: ["subject_id", "student_id", "day", "slot"], mf_exams: ["id"], mf_tests: ["id"], mf_test_attempts: ["id"] };
function orderBy(q, cols) { cols.forEach(function (c) { q = q.order(c); }); return q; }
function backupDl(status) {
  var data = { app: "math-faculty", version: 1, at: new Date().toISOString(), by: ME && ME.login, tables: {} }, skipped = [];
  return seq(BK_TABLES, function (tb) {
    if (status) status(t("bkTable").replace("%", tb));
    return fetchAll(function () { return orderBy(sb.from(tb).select("*"), BK_ORDER[tb] || []); }).then(function (rows) { data.tables[tb] = rows; }, function () { skipped.push(tb); });
  }).then(function () {
    var n = Object.keys(data.tables).reduce(function (a, k) { return a + data.tables[k].length; }, 0);
    var a = document.createElement("a"), blob = new Blob([JSON.stringify(data)], { type: "application/json" });
    a.href = URL.createObjectURL(blob); a.download = "mf-backup-" + today() + ".json";
    document.body.appendChild(a); a.click(); setTimeout(function () { URL.revokeObjectURL(a.href); a.remove(); }, 2000);
    return sb.from("mf_settings").upsert({ key: "backup", value: { at: data.at, by: data.by, rows: n }, updated_at: data.at }).then(function () { SET.backup = { at: data.at, by: data.by, rows: n }; return { rows: n, skipped: skipped }; });
  });
}
// восстановление: только добавляет недостающее и обновляет совпадающее, ничего не удаляет
var RS_KEYS = { subjects: "id", grades: "subject_id,student_id,kind,day", mf_settings: "key", mf_attendance: "subject_id,student_id,day,slot", mf_exams: "id" };
function restoreDlg() {
  var inp = document.createElement("input"); inp.type = "file"; inp.accept = ".json,application/json";
  inp.onchange = function () {
    var f = inp.files && inp.files[0]; if (!f) return;
    var fr = new FileReader();
    fr.onload = function () {
      var d; try { d = JSON.parse(fr.result); } catch (x) { return alert(t("rsBad")); }
      if (!d || d.app !== "math-faculty" || !d.tables) return alert(t("rsBad"));
      var tb = d.tables, parts = ["subjects", "enrollments", "grades", "mf_attendance", "mf_exams", "mf_settings"].filter(function (k) { return Array.isArray(tb[k]) && tb[k].length; });
      var sum = parts.map(function (k) { return k + ": " + tb[k].length; }).join(", ");
      if (!parts.length) return alert(t("rsBad"));
      if (!confirm(t("rsQ").replace("%1", fdate(String(d.at).slice(0, 10))).replace("%2", sum))) return;
      var box = $("mbk"); msg(box, t("loading"));
      seq(parts, function (k) {
        var rows = tb[k].map(function (r) { var o = Object.assign({}, r); if (k === "mf_settings" && o.key === "backup") return null; return o; }).filter(Boolean);
        if (k === "subjects") rows = rows.map(function (r) { var o = {}; ["id", "name", "dept", "teacher_id", "syllabus", "grp", "teachers", "teacher_ids"].forEach(function (c) { if (c in r) o[c] = r[c]; }); return o; });
        msg(box, t("rsPart").replace("%", k));
        if (k === "enrollments") {
          return fetchAll(function () { return sb.from("enrollments").select("subject_id, student_id").order("subject_id").order("student_id"); }).then(function (have) {
            var got = {}; have.forEach(function (x) { got[x.subject_id + "|" + x.student_id] = 1; });
            var miss = rows.filter(function (x) { return !got[x.subject_id + "|" + x.student_id]; }).map(function (x) { return { subject_id: x.subject_id, student_id: x.student_id }; });
            return seq(chunks(miss, 500), function (c) { return sb.from("enrollments").insert(c).then(must); });
          });
        }
        return seq(chunks(rows, 500), function (c) { return sb.from(k).upsert(c, { onConflict: RS_KEYS[k] }).then(must); });
      }).then(function () { msg(box, t("rsDone")); }, function (err) { msg(box, errText(err), true); });
    };
    fr.readAsText(f);
  };
  inp.click();
}

/* ---------- место для файлов ---------- */
var STORE_LIMIT = 1024 * 1024 * 1024; // 1 ГБ на бесплатном тарифе Supabase
function storageInfo(el) {
  sb.rpc("mf_storage_usage").then(function (r) {
    if (r.error) { el.innerHTML = '<p class="sub">' + e(needSql(r.error) ? t("needSql6") : errText(r.error)) + '</p>'; return; }
    var rows = r.data || [], tot = rows.reduce(function (a, x) { return a + (+x.bytes || 0); }, 0), pct = Math.min(100, Math.round(tot * 100 / STORE_LIMIT));
    el.innerHTML = '<div style="height:12px;border-radius:6px;background:var(--line);overflow:hidden"><div style="height:100%;width:' + pct + '%;background:' + (pct > 85 ? "#be123c" : pct > 60 ? "#b45309" : "#047857") + '"></div></div>' +
      '<p class="cl-note" style="margin-top:6px">' + e(t("stUsed").replace("%1", fsize(tot)).replace("%2", pct)) + (rows.length ? ' · ' + rows.map(function (x) { return e(x.bucket) + ': ' + fsize(+x.bytes || 0) + ' (' + x.files + ')'; }).join(", ") : '') + '</p>';
  }, function (err) { el.textContent = errText(err); });
}
function cleanChat(months, el) {
  var d = new Date(); d.setMonth(d.getMonth() - months);
  var iso = d.toISOString();
  msg(el, t("loading"));
  return fetchAll(function () { return sb.from("messages").select("id, file_path, body").not("file_path", "is", null).lt("created_at", iso).order("id"); }).then(function (ms) {
    if (!ms.length) { msg(el, t("clNone")); return; }
    if (!confirm(t("clQ").replace("%1", ms.length).replace("%2", months))) { msg(el, ""); return; }
    var done = 0;
    return seq(chunks(ms, 100), function (c) {
      return sb.storage.from("chat").remove(c.map(function (m) { return m.file_path; })).then(function () {
        return seq(c, function (m) {
          return sb.from("messages").update({ file_path: null, file_type: null, file_name: null, body: isLabel(m.body) ? t("fileGone") : m.body }).eq("id", m.id).then(function () { done++; msg(el, t("made").replace("%1", done).replace("%2", ms.length) + "…"); });
        });
      });
    }).then(function () { msg(el, t("clDone").replace("%", done)); });
  }).catch(function (err) { msg(el, errText(err), true); });
}

/* ---------- журнал изменений баллов ---------- */
function gradeLogDlg(subjectId, title) {
  var box = document.createElement("div"); box.className = "mdl";
  box.innerHTML = '<div class="card cl-f" style="max-width:720px;width:100%;max-height:92vh;overflow:auto"><h3>🕘 ' + e(t("logT")) + (title ? ' · ' + e(title) : '') + '</h3><p class="cl-msg" id="lgm">' + e(t("loading")) + '</p><div id="lgb"></div><div class="cl-act"><button type="button" class="btn2" style="margin:0" data-x="1">' + e(t("close")) + '</button></div></div>';
  document.body.appendChild(box);
  box.onclick = function (ev) { if (ev.target === box || (ev.target.dataset && ev.target.dataset.x)) box.remove(); };
  var q = sb.from("mf_grade_log").select("*").order("id", { ascending: false }).limit(300);
  if (subjectId) q = q.eq("subject_id", subjectId);
  Promise.all([q, allRows(function () { return sb.from("subjects").select("id, name, grp").order("id"); })]).then(function (rs) {
    if (rs[0].error) return msg($("lgm"), needSql(rs[0].error) ? t("needSql6") : errText(rs[0].error), true);
    var L = rs[0].data || [], SN = {}; (rs[1].data || []).forEach(function (s) { SN[s.id] = s.name + (s.grp ? " · " + s.grp : ""); });
    msg($("lgm"), L.length ? "" : t("empty"));
    var kn = { w: t("dayS"), r1: t("r1"), r2: t("r2"), ex: t("ex"), rx: t("rx") };
    $("lgb").innerHTML = L.length ? '<div class="jt"><table><tr><th>' + e(t("logWhen")) + '</th><th class="nm">' + e(t("logWho")) + '</th>' + (subjectId ? '' : '<th>' + e(t("subject")) + '</th>') + '<th>' + e(t("st")) + '</th><th>' + e(t("logWhat")) + '</th><th>' + e(t("logWas")) + '</th><th>' + e(t("logNow")) + '</th></tr>' +
      L.map(function (x) {
        var p = PEOPLE[x.student_id];
        return '<tr><td>' + ftime(x.at) + '</td><td class="nm l">' + e(x.actor_name || "—") + '</td>' + (subjectId ? '' : '<td class="l">' + e(SN[x.subject_id] || x.subject_id) + '</td>') + '<td class="l">' + e(p ? (p.full_name || p.login) : "…" + String(x.student_id).slice(-4)) + '</td><td>' + e((kn[x.kind] || x.kind) + (x.kind === "w" ? " " + fdate(x.day).slice(0, 5) : "")) + '</td><td>' + (x.old_value == null ? "—" : +x.old_value) + '</td><td><b>' + (x.new_value == null ? "✕" : +x.new_value) + '</b></td></tr>';
      }).join("") + '</table></div>' : '';
  });
}
function loadPeople() {
  if (Object.keys(PEOPLE).length) return Promise.resolve();
  return fetchAll(function () { return sb.from("profiles").select("id, full_name, login, role, grp, blocked").order("id"); }).then(function (ps) { ps.forEach(function (p) { PEOPLE[p.id] = p; }); }, function () {});
}

/* ---------- двухэтапный вход (код из приложения) ---------- */
function mfaState() {
  if (!sb.auth.mfa) return Promise.resolve({ ok: false });
  return Promise.all([sb.auth.mfa.listFactors(), sb.auth.mfa.getAuthenticatorAssuranceLevel()]).then(function (rs) {
    var f = (rs[0].data && (rs[0].data.totp || rs[0].data.all || [])) || [], lv = rs[1].data || {};
    var ver = f.filter(function (x) { return x.status === "verified"; });
    return { ok: true, factors: f, verified: ver, current: lv.currentLevel, next: lv.nextLevel, need: lv.nextLevel === "aal2" && lv.currentLevel !== "aal2" };
  }, function () { return { ok: false }; });
}
// после пароля: если включён второй шаг — спрашиваем код
function mfaPrompt(done) {
  mfaState().then(function (st) {
    if (!st.ok || !st.need || !st.verified.length) return done(true);
    var v = $("clv"), fid = st.verified[0].id;
    v.innerHTML = '<form class="card cl-f cl-login" id="fmfa"><h3>🔐 ' + e(t("mfaT")) + '</h3><p class="cl-note">' + e(t("mfaAsk")) + '</p>' +
      '<input name="c" inputmode="numeric" autocomplete="one-time-code" maxlength="6" placeholder="123456" required style="font-size:22px;letter-spacing:4px;text-align:center">' +
      '<button class="btn2">' + e(t("inBtn")) + '</button><button type="button" class="cl-b" id="bmfx">' + e(t("logout")) + '</button><p class="cl-msg" id="mmfa"></p></form>';
    $("bmfx").onclick = function () { sb.auth.signOut().then(function () { USER = ME = null; LAST = who(); X.render(); }); };
    $("fmfa").onsubmit = function (ev) {
      ev.preventDefault(); var code = ev.target.c.value.replace(/\D/g, "");
      if (code.length !== 6) return msg($("mmfa"), t("mfaBad"), true);
      sb.auth.mfa.challenge({ factorId: fid }).then(function (r) {
        if (r.error) throw r.error;
        return sb.auth.mfa.verify({ factorId: fid, challengeId: r.data.id, code: code });
      }).then(function (r) {
        if (r.error) throw r.error;
        done(true);
      }).catch(function () { msg($("mmfa"), t("mfaBad"), true); });
    };
  });
}
function mfaCard(el) {
  mfaState().then(function (st) {
    if (!st.ok) { el.innerHTML = ''; return; }
    if (st.verified.length) {
      el.innerHTML = '<div class="card cl-f"><h3>🔐 ' + e(t("mfaT")) + ': ' + e(t("mfaOn")) + '</h3><p class="cl-note">' + e(t("mfaOnHint")) + '</p><div class="cl-act"><button type="button" class="cl-b dng" id="bmfoff">' + e(t("mfaOff")) + '</button></div><p class="cl-msg" id="mmf"></p></div>';
      $("bmfoff").onclick = function () {
        if (!confirm(t("mfaOffQ"))) return;
        sb.auth.mfa.unenroll({ factorId: st.verified[0].id }).then(function (r) { if (r.error) throw r.error; mfaCard(el); }).catch(function (err) { msg($("mmf"), errText(err), true); });
      };
      return;
    }
    el.innerHTML = '<div class="card cl-f"><h3>🔐 ' + e(t("mfaT")) + ': ' + e(t("mfaOffS")) + '</h3><p class="cl-note">' + e(t("mfaWhy")) + '</p><div class="cl-act"><button type="button" class="cl-b pri" id="bmfon">' + e(t("mfaEnable")) + '</button></div><div id="mfq"></div><p class="cl-msg" id="mmf"></p></div>';
    $("bmfon").onclick = function () {
      var btn = this; btn.disabled = true;
      // недоделанные попытки убираем, чтобы не мешали
      seq(st.factors.filter(function (x) { return x.status !== "verified"; }), function (x) { return sb.auth.mfa.unenroll({ factorId: x.id }); }).then(function () {
        return sb.auth.mfa.enroll({ factorType: "totp", friendlyName: "mf-" + Date.now() });
      }).then(function (r) {
        if (r.error) throw r.error;
        var fid = r.data.id, qr = r.data.totp && r.data.totp.qr_code, sec = r.data.totp && r.data.totp.secret;
        $("mfq").innerHTML = '<p class="cl-note">' + e(t("mfaScan")) + '</p>' + (qr ? '<img src="' + e(qr) + '" alt="QR" style="width:200px;height:200px;background:#fff;padding:8px;border-radius:12px">' : '') +
          '<p class="cl-note">' + e(t("mfaKey")) + ' <code style="word-break:break-all">' + e(sec || "") + '</code></p>' +
          '<input class="cl-in" id="mfc" inputmode="numeric" maxlength="6" placeholder="123456" style="font-size:20px;letter-spacing:4px;text-align:center;max-width:220px"><div class="cl-act"><button type="button" class="cl-b pri" id="bmfv">' + e(t("mfaConfirm")) + '</button></div>';
        $("bmfv").onclick = function () {
          var code = $("mfc").value.replace(/\D/g, "");
          sb.auth.mfa.challenge({ factorId: fid }).then(function (c) {
            if (c.error) throw c.error;
            return sb.auth.mfa.verify({ factorId: fid, challengeId: c.data.id, code: code });
          }).then(function (v2) { if (v2.error) throw v2.error; mfaCard(el); }).catch(function () { msg($("mmf"), t("mfaBad"), true); });
        };
      }).catch(function (err) { btn.disabled = false; msg($("mmf"), errText(err), true); });
    };
  });
}

/* ---------- админ ---------- */
var AQ = "", TMP = null, ADMTAB = "people";
// вкладки страницы администратора; ADM_EXTRA/ADM_BIND дополняются другими частями
var ADM_TABS = [["people", "👥", "tabPeople"], ["study", "📚", "tabStudy"], ["settings", "⚙", "tabSettings"]];
var ADM_EXTRA = [], ADM_BIND = [];
function rpc(name, args) { return sb.rpc(name, args).then(function (r) { if (r.error) throw r.error; return r; }); }
// отдельный клиент, чтобы создание аккаунта не выкинуло администратора из его входа
function tmpClient() { if (!TMP) TMP = window.supabase.createClient(CFG.url, CFG.key, { auth: { persistSession: false, autoRefreshToken: false, detectSessionInUrl: false, storageKey: "mf-admin-new" } }); return TMP; }
function genPw(n) { n = n || 10; var c = "abcdefghjkmnpqrstuvwxyz23456789", a = new Uint32Array(n), r = ""; crypto.getRandomValues(a); for (var i = 0; i < n; i++) r += c[a[i] % c.length]; return r; }
// Создание аккаунта: сначала функцией в базе (без писем и лимитов), если её нет — обычной регистрацией.
// Пароли, заданные администратором, сохраняются в таблице mf_credentials (видна только администратору).
var CREDS = {}, CRED_OK = true;
function loadCreds() {
  return allRows(function () { return sb.from("mf_credentials").select("*").order("user_id"); }).then(function (r) {
    CRED_OK = !r.error; CREDS = {};
    (r.data || []).forEach(function (c) { CREDS[c.user_id] = c; });
  }, function () { CRED_OK = false; });
}
function saveCred(id, login, pw) {
  if (!id || !pw) return Promise.resolve();
  CREDS[id] = { user_id: id, login: login, password: pw };
  return sb.from("mf_credentials").upsert({ user_id: id, login: login, password: pw, updated_at: new Date().toISOString() }).then(function (r) { if (r.error) CRED_OK = false; }, function () { CRED_OK = false; });
}
function setPassword(u, pw) {
  return rpc("mf_admin_set_password", { p_id: u.id, p_password: pw }).then(function () { return saveCred(u.id, u.login, pw); });
}
function createUser(o) {
  return createUser0(o).then(function (id) {
    return saveCred(id, o.login, o.pw).then(function () { return o.spec && id ? setSpec(id, o.spec) : null; }).then(function () { return id; });
  });
}
// Окно «Логины и пароли»: все аккаунты, поиск, копирование, пароли для тех, у кого он не сохранён
function credsDlg(all) {
  var box = document.createElement("div"), q = "", busy = false;
  box.className = "mdl";
  var people = all.filter(function (u) { return live(u) && u.role !== "pending"; }).sort(function (a, b) {
    var ra = a.role === "student" ? 1 : 0, rb = b.role === "student" ? 1 : 0;
    return ra - rb || String(a.grp || "").localeCompare(String(b.grp || ""), "ru", { numeric: true }) || String(a.full_name || "").localeCompare(String(b.full_name || ""));
  });
  box.innerHTML = '<div class="card cl-f" style="max-width:640px;width:100%;max-height:92vh;overflow:auto" id="crd"></div>';
  document.body.appendChild(box);
  var c = box.querySelector("#crd");
  function line(u) { var cr = CREDS[u.id]; return t("fio") + ": " + (u.full_name || "") + "\n" + t("lg") + ": " + u.login + "\n" + t("pw") + ": " + (cr ? cr.password : "—") + "\n" + location.origin + location.pathname; }
  function rows() {
    var ql = q.trim().toLowerCase(), list = people.filter(function (u) { return !ql || ((u.full_name || "") + " " + u.login + " " + (u.grp || "")).toLowerCase().indexOf(ql) > -1; });
    return list.map(function (u) {
      var cr = CREDS[u.id];
      return '<tr data-id="' + u.id + '"><td class="nm l">' + e(u.full_name || "") + '</td><td>' + e(u.role === "student" ? (u.grp || "") : t("role")[u.role]) + '</td><td><b>' + e(u.login) + '</b></td><td>' +
        (cr ? '<code style="font-size:15px">' + e(cr.password) + '</code>' : '<span class="sub">—</span>') + '</td><td style="white-space:nowrap">' +
        (cr ? '<button type="button" class="cl-b" data-cp="1">' + e(t("copy")) + '</button> ' : '') + '<button type="button" class="cl-b" data-np="1" title="' + e(t("pwBtn")) + '">🔑</button></td></tr>';
    }).join("");
  }
  function draw() {
    var miss = people.filter(function (u) { return !CREDS[u.id] && u.id !== ME.id; });
    c.innerHTML = '<h3>🔐 ' + e(t("credT")) + '</h3>' + (CRED_OK ? '' : '<p class="cl-msg bad">' + e(t("needSql5")) + '</p>') +
      '<input class="cl-in" id="crq" placeholder="🔍 ' + e(t("findU")) + '" value="' + e(q) + '">' +
      (miss.length ? '<p class="cl-note">' + e(t("credMiss").replace("%", miss.length)) + ' <button type="button" class="cl-b" data-bulk="1">' + e(t("credBulk")) + '</button></p>' : '') +
      '<p class="cl-msg" id="crm"></p><div class="jt"><table id="crt"><tr><th class="nm">' + e(t("fio")) + '</th><th>' + e(t("grp")) + '</th><th>' + e(t("lg")) + '</th><th>' + e(t("pw")) + '</th><th></th></tr>' + rows() +
      '</table></div><div class="cl-act"><button type="button" class="cl-b pri" data-csv="1">⬇ ' + e(t("dlCsv")) + '</button><button type="button" class="btn2" style="margin:0" data-x="1">' + e(t("close")) + '</button></div>';
    $("crq").oninput = function () { q = this.value; var tb = $("crt"); tb.innerHTML = tb.rows[0].outerHTML + rows(); };
  }
  function byId(id) { return people.filter(function (u) { return u.id === id; })[0]; }
  box.onclick = function (ev) {
    var b = ev.target.closest ? ev.target.closest("button") : null, d = b ? b.dataset : {};
    if ((ev.target === box || d.x) && !busy) { box.remove(); adminV(); return; }
    if (!b || b.disabled || busy) return;
    var tr = b.closest("tr"), u = tr && byId(tr.dataset.id);
    if (d.cp && u && navigator.clipboard) navigator.clipboard.writeText(line(u)).then(function () { b.textContent = t("copied"); }, function () {});
    if (d.np && u) {
      var np = prompt(t("pwSetQ").replace("%", u.full_name || u.login), genPw(8)); if (np == null) return;
      if (np.trim().length < 8) return alert(t("pwShort"));
      setPassword(u, np.trim()).then(draw, function (err) { msg($("crm"), errText(err), true); });
    }
    if (d.bulk) {
      var miss = people.filter(function (x) { return !CREDS[x.id] && x.id !== ME.id; });
      if (!confirm(t("credBulkQ").replace("%", miss.length))) return;
      busy = true; var i = 0, bad = 0;
      (function next() {
        if (i >= miss.length) { busy = false; draw(); if (bad) msg($("crm"), t("credBad").replace("%", bad), true); return; }
        var x = miss[i++]; msg($("crm"), t("made").replace("%1", i).replace("%2", miss.length) + "…");
        setPassword(x, genPw(8)).catch(function () { bad++; }).then(next);
      })();
    }
    if (d.csv) csvDl([["№", t("fio"), t("roleL"), t("grp"), t("lg"), t("pw"), t("site")]].concat(people.map(function (u, i) { var cr = CREDS[u.id]; return [i + 1, u.full_name || "", t("role")[u.role] || u.role, u.grp || "", u.login, cr ? cr.password : "", location.origin + location.pathname]; })), "loginy-paroli.csv");
  };
  draw();
}
function createUser0(o) {
  return sb.rpc("mf_admin_create_user", { p_login: o.login, p_password: o.pw, p_full_name: o.fio, p_role: o.role, p_dept: o.dept, p_grp: o.grp || "" }).then(function (r) {
    if (!r.error) return r.data;
    if (/занят/i.test(r.error.message)) throw new Error(t("taken") + " (" + o.login + ")");
    if (needSql(r.error) || /permission denied/i.test(r.error.message)) return viaSignUp(o);
    throw r.error;
  });
}
function viaSignUp(o) {
  return tmpClient().auth.signUp({ email: o.login + "@" + DOMAIN, password: o.pw, options: { data: { full_name: o.fio } } }).then(function (r) {
    if (r.error) throw (/registered|exists|already/i.test(r.error.message) ? new Error(t("taken") + " (" + o.login + ")") : r.error);
    var u = r.data && r.data.user;
    if (!u || (u.identities && !u.identities.length)) throw new Error(t("taken") + " (" + o.login + ")");
    try { TMP.auth.signOut({ scope: "local" }).catch(function () {}); } catch (x) {}
    return rpc("mf_admin_setup_user", { p_id: u.id, p_login: o.login, p_full_name: o.fio, p_role: o.role, p_dept: o.dept, p_grp: o.grp || "" }).then(function () { return u.id; });
  });
}
// ФИО → латинский логин: «Ахмедов Фаррух Рустамович» → «akhmedov.f»
var TR = { "а": "a", "б": "b", "в": "v", "г": "g", "ғ": "gh", "д": "d", "е": "e", "ё": "yo", "ж": "zh", "з": "z", "и": "i", "ӣ": "i", "й": "y", "к": "k", "қ": "q", "л": "l", "м": "m", "н": "n", "о": "o", "п": "p", "р": "r", "с": "s", "т": "t", "у": "u", "ӯ": "u", "ф": "f", "х": "kh", "ҳ": "h", "ц": "ts", "ч": "ch", "ҷ": "j", "ш": "sh", "щ": "sch", "ъ": "", "ы": "y", "ь": "", "э": "e", "ю": "yu", "я": "ya" };
function lat(w) { return String(w || "").toLowerCase().split("").map(function (c) { return TR[c] !== undefined ? TR[c] : /[a-z0-9]/.test(c) ? c : ""; }).join(""); }
function makeLogin(fio, used) {
  var w = fio.split(/\s+/).filter(Boolean), base = lat(w[0]).slice(0, 22) || "student", i1 = lat(String(w[1] || "").charAt(0)), i2 = lat(String(w[2] || "").charAt(0));
  var tries = [i1 ? base + "." + i1 : base, i1 && i2 ? base + "." + i1 + i2 : null].filter(Boolean);
  for (var k = 0; k < tries.length; k++) if (tries[k].length >= 3 && !used[tries[k]]) { used[tries[k]] = 1; return tries[k]; }
  for (var n = 2; n < 1000; n++) { var c = tries[0] + n; if (c.length >= 3 && !used[c]) { used[c] = 1; return c; } }
  return base + Date.now() % 100000;
}
function csvDl(rows, name) {
  var txt = "﻿" + rows.map(function (r) { return r.map(function (x) { x = String(x == null ? "" : x); return /[";\n]/.test(x) ? '"' + x.replace(/"/g, '""') + '"' : x; }).join(";"); }).join("\r\n");
  var a = document.createElement("a"); a.href = URL.createObjectURL(new Blob([txt], { type: "text/csv;charset=utf-8" })); a.download = name;
  document.body.appendChild(a); a.click(); setTimeout(function () { URL.revokeObjectURL(a.href); a.remove(); }, 1000);
}
// Добавление целой группы: вставить ФИО по строкам → логины и пароли создаются сами
function syncText(x) { return x.noSched ? t("grpNoSch") : t("syncDone").replace("%1", x.total).replace("%2", x.created).replace("%3", x.enrolled); }
function errText4(err) { return /grp|teacher_ids|teachers/.test(String(err && err.message)) && needSql(err) ? t("needSql4") : errText(err); }
function groupOpts(sel, existing) {
  var sc = SCH(), seen = {}, h = '<option value="">' + e(t("pickGrp")) + '</option>';
  if (sc) sc.groups.forEach(function (g) { seen[g.id] = 1; h += '<option value="' + e(g.id) + '"' + (g.id === sel ? " selected" : "") + '>' + e(g.id + " · " + g.spec) + '</option>'; });
  (existing || []).forEach(function (u) { var g = u.role === "student" && u.grp; if (g && !seen[g]) { seen[g] = 1; h += '<option value="' + e(g) + '"' + (g === sel ? " selected" : "") + '>' + e(g) + '</option>'; } });
  if (sel && !seen[sel]) h += '<option value="' + e(sel) + '" selected>' + e(sel) + '</option>';
  return h + '<option value="__other">' + e(t("otherGrp")) + '</option>';
}
function groupAddDlg(existing, preset) {
  var box = document.createElement("div"), ROWS = [], busy = false; box.className = "mdl";
  var used = {}; existing.forEach(function (u) { if (u.login) used[String(u.login).toLowerCase()] = 1; });
  box.innerHTML = '<div class="card cl-f" style="max-width:560px;width:100%;max-height:92vh;overflow:auto" id="gad"></div>';
  document.body.appendChild(box);
  var c = box.querySelector("#gad"), G = { grp: (preset && preset.grp) || "", dept: (preset && preset.dept) || "", spec: (preset && preset.spec) || "", names: "", sync: "" };
  function step1() {
    c.innerHTML = '<h3>' + e(preset ? t("addToGrp") + " " + G.grp : t("grpT")) + '</h3><p class="cl-note">' + e(t("grpHint")) + '</p>' +
      '<label>' + e(t("grp")) + '<select class="cl-in" id="ggs">' + groupOpts(G.grp, existing) + '</select></label>' +
      '<input class="cl-in" id="gg" maxlength="40" value="' + e(G.grp) + '" placeholder="' + e(t("grpName")) + '" hidden>' +
      '<p class="cl-note" id="gsi"></p>' +
      '<label>' + e(t("spec")) + '<select class="cl-in" id="gs">' + specOpts(G.spec) + '</select></label>' +
      '<label>' + e(t("dept")) + '<select class="cl-in" id="gd"><option value="">—</option>' + deptOpts(G.dept) + '</select></label>' +
      '<label>' + e(t("fioList")) + '<textarea class="cl-in" id="gn" style="min-height:200px" placeholder="' + e(t("fioPh")) + '">' + e(G.names) + '</textarea></label>' +
      '<div class="cl-act"><button type="button" class="btn2" style="margin:0" data-go="1">' + e(t("prep")) + '</button><button type="button" class="cl-b" data-x="1">' + e(t("close")) + '</button></div><p class="cl-msg" id="gm"></p>';
    $("ggs").onchange = grpInfo; grpInfo();
    if (G.spec) $("gs").value = G.spec;
  }
  function grpInfo() {
    var sel = $("ggs"); if (!sel) return;
    $("gg").hidden = sel.value !== "__other";
    var sg = sel.value && sel.value !== "__other" ? schedGroup(sel.value) : null, n = sg ? groupSubjects(sg.id).length : 0;
    $("gsi").textContent = sg ? t("grpFromSch").replace("%", n) : (sel.value && sel.value !== "__other" ? t("grpNoSch") : "");
    if (sg) { var sp = specFor(sg.spec); if (sp) $("gs").value = sp; }
  }
  function step2() {
    G.grp = ($("ggs").value === "__other" ? $("gg").value : $("ggs").value).trim(); G.dept = $("gd").value; G.spec = $("gs").value; G.names = $("gn").value;
    var seen = {}, names = G.names.split(/\r?\n/).map(function (x) { return x.replace(/^[\s\d.)\-–—]+/, "").replace(/\s+/g, " ").trim(); })
      .filter(function (x) { var k = x.toLowerCase(); if (!x || seen[k]) return false; seen[k] = 1; return true; });
    if (!G.grp) return msg($("gm"), t("grpNeed"), true);
    if (!names.length) return msg($("gm"), t("noNames"), true);
    if (G.spec && !SPEC_OK) return specReady().then(function (ok) { if (ok) step2(); else msg($("gm"), t("needSql3"), true); });
    var u2 = Object.assign({}, used);
    ROWS = names.map(function (n) { return { fio: n.slice(0, 120), login: makeLogin(n, u2), pw: genPw(8), st: "" }; });
    draw(false);
  }
  function table() {
    return '<div class="jt"><table><tr><th>№</th><th class="nm">' + e(t("fio")) + '</th><th>' + e(t("lg")) + '</th><th>' + e(t("pw")) + '</th><th></th></tr>' +
      ROWS.map(function (r, i) { return '<tr><td>' + (i + 1) + '</td><td class="nm l">' + e(r.fio) + '</td><td>' + e(r.login) + '</td><td><code>' + e(r.pw) + '</code></td><td>' + (r.st === "ok" ? "✓" : r.st ? '<span class="bad" title="' + e(r.st) + '">⚠ ' + e(r.st) + '</span>' : "") + '</td></tr>'; }).join("") + '</table></div>';
  }
  function draw(finished) {
    var okN = ROWS.filter(function (r) { return r.st === "ok"; }).length;
    c.innerHTML = '<h3>' + e(t("grp")) + ' ' + e(G.grp) + ' · ' + ROWS.length + '</h3>' + (G.spec ? '<p class="cl-note">' + e(G.spec) + '</p>' : '') + table() +
      (finished
        ? '<p class="cl-msg ' + (okN === ROWS.length ? "ok" : "bad") + '">' + e(t("made").replace("%1", okN).replace("%2", ROWS.length)) + '</p>' + (G.sync ? '<p class="cl-note">' + e(G.sync) + '</p>' : '') +
          '<div class="cl-act"><button type="button" class="cl-b pri" data-csv="1">⬇ ' + e(t("dlCsv")) + '</button><button type="button" class="cl-b" data-cpa="1">' + e(t("copyAll")) + '</button>' +
          (okN < ROWS.length ? '<button type="button" class="cl-b" data-go2="1">' + e(t("retry")) + '</button>' : '') + '<button type="button" class="btn2" style="margin:0" data-x="1">' + e(t("done")) + '</button></div>'
        : '<p class="cl-msg" id="gm"></p><div class="cl-act"><button type="button" class="btn2" style="margin:0" data-go2="1">' + e(t("createN").replace("%", ROWS.length)) + '</button><button type="button" class="cl-b" data-back="1">' + e(t("back")) + '</button></div>');
  }
  function run() {
    if (busy) return; busy = true; box.dataset.ok = "1";
    var todo = ROWS.filter(function (r) { return r.st !== "ok"; }), i = 0;
    [].forEach.call(c.querySelectorAll("button"), function (b) { b.disabled = true; });
    (function next() {
      if (i >= todo.length) {
        ROWS.forEach(function (r) { if (r.st === "ok") used[r.login] = 1; });
        if (!ROWS.some(function (r) { return r.st === "ok"; })) { busy = false; return draw(true); }
        var m2 = $("gm") || c.querySelector(".cl-msg"); if (m2) msg(m2, t("syncing"));
        return syncGroup(G.grp, G.dept ? +G.dept : null).then(function (x) { G.sync = syncText(x); }, function (err) { G.sync = errText4(err); })
          .then(function () { busy = false; draw(true); });
      }
      var r = todo[i++], m = $("gm") || c.querySelector(".cl-msg");
      if (m) msg(m, t("made").replace("%1", ROWS.filter(function (x) { return x.st === "ok"; }).length).replace("%2", ROWS.length) + "…");
      createUser({ login: r.login, pw: r.pw, fio: r.fio, role: "student", dept: G.dept ? +G.dept : null, grp: G.grp, spec: G.spec })
        .then(function () { r.st = "ok"; }, function (err) { r.st = (err && err.message) || String(err); })
        .then(next);
    })();
  }
  function plain() { return ROWS.filter(function (r) { return r.st === "ok"; }).map(function (r, i) { return (i + 1) + ". " + r.fio + " — " + t("lg") + ": " + r.login + ", " + t("pw") + ": " + r.pw; }).join("\n") + "\n" + location.origin + location.pathname; }
  box.onclick = function (ev) {
    var b = ev.target.closest ? ev.target.closest("button") : null, d = b ? b.dataset : {};
    if ((ev.target === box || d.x) && !busy) { box.remove(); if (box.dataset.ok) adminV(); return; }
    if (!b || b.disabled) return;
    if (d.go) step2();
    if (d.back) { step1(); }
    if (d.go2) run();
    if (d.csv) csvDl([["№", t("fio"), t("grp"), t("spec"), t("lg"), t("pw"), t("site")]].concat(ROWS.filter(function (r) { return r.st === "ok"; }).map(function (r, i) { return [i + 1, r.fio, G.grp, G.spec, r.login, r.pw, location.origin + location.pathname]; })), "gruppa-" + (lat(G.grp) || G.grp.replace(/[^\w-]/g, "") || "list") + ".csv");
    if (d.cpa && navigator.clipboard) navigator.clipboard.writeText(plain()).then(function () { b.textContent = t("copied"); }, function () {});
  };
  step1();
}
function userDlg(kind) {
  var staff = kind === "staff", box = document.createElement("div"); box.className = "mdl";
  box.innerHTML = '<form class="card cl-f" style="max-width:440px;width:100%"><h3>' + e(staff ? t("newStaffT") : t("newStudT")) + '</h3>' +
    '<input name="f" placeholder="' + e(t("fio")) + '" maxlength="120" required>' +
    '<input name="l" placeholder="' + e(t("lg")) + '" autocapitalize="none" spellcheck="false" required><p class="cl-note">' + e(t("lgHint")) + '</p>' +
    '<div class="row" style="gap:8px;flex-wrap:nowrap"><input class="cl-in" name="p" placeholder="' + e(t("pw")) + '" autocomplete="off" required style="flex:1"><button type="button" class="cl-b" data-g="1">' + e(t("genPw")) + '</button></div>' +
    (staff ? '<label>' + e(t("roleL")) + '<select name="r"><option value="teacher">' + e(t("role").teacher) + '</option><option value="admin">' + e(t("role").admin) + '</option></select></label>' +
      '<label>' + e(t("dept")) + '<select name="d"><option value="">—</option>' + deptOpts("") + '</select></label>'
      : '<label>' + e(t("grp")) + '<input name="g" maxlength="40" list="mf-grps" autocomplete="off"></label><datalist id="mf-grps">' + (SCH() ? SCH().groups.map(function (g) { return '<option value="' + e(g.id) + '">' + e(g.spec) + '</option>'; }).join("") : '') + '</datalist><label>' + e(t("spec")) + '<select name="sp">' + specOpts("") + '</select></label><label>' + e(t("dept")) + '<select name="d"><option value="">—</option>' + deptOpts("") + '</select></label>') +
    '<div class="cl-act"><button class="btn2" style="margin:0">' + e(t("create")) + '</button><button type="button" class="cl-b" data-x="1">' + e(t("close")) + '</button></div><p class="cl-msg" id="mnu"></p></form>';
  document.body.appendChild(box);
  var f = box.querySelector("form"); f.p.value = genPw(); f.f.focus();
  if (f.g) f.g.oninput = function () { var sg = schedGroup(f.g.value.trim()), sp = sg && specFor(sg.spec); if (sp && f.sp) f.sp.value = sp; };
  box.onclick = function (ev) {
    var d = ev.target.dataset || {};
    if (ev.target === box || d.x) { box.remove(); if (box.dataset.ok) adminV(); }
    if (d.g) f.p.value = genPw();
    if (d.cp) { var tx = box.querySelector("pre").textContent; (navigator.clipboard ? navigator.clipboard.writeText(tx) : Promise.reject()).then(function () { ev.target.textContent = t("copied"); }, function () {}); }
  };
  f.onsubmit = function (ev) {
    ev.preventDefault();
    var fio = f.f.value.trim(), l = f.l.value.trim().toLowerCase(), pw = f.p.value.trim(), mm = $("mnu"), btn = f.querySelector(".btn2");
    var rl = staff ? f.r.value : "student", dp = f.d.value ? +f.d.value : null, gp = staff ? "" : f.g.value.trim();
    if (!fio) return;
    if (!/^[a-z0-9._-]{3,30}$/.test(l)) return msg(mm, t("lgHint"), true);
    if (pw.length < 8) return msg(mm, t("pwShort"), true);
    if (!staff && f.sp.value && !SPEC_OK) return specReady().then(function (ok) { if (ok) f.requestSubmit ? f.requestSubmit() : f.onsubmit(ev); else msg(mm, t("needSql3"), true); });
    msg(mm, t("loading")); btn.disabled = true;
    var extra = "";
    createUser({ login: l, pw: pw, fio: fio, role: rl, dept: dp, grp: gp, spec: staff ? "" : f.sp.value }).then(function () {
      // студенту — предметы его группы из расписания; преподавателю — его предметы по фамилии
      if (!staff && gp) return syncGroup(gp, dp).then(function (x) { extra = syncText(x); }, function (err) { extra = errText4(err); });
      if (staff) return Promise.all([allRows(function () { return sb.from("subjects").select("*").order("id"); }), allRows(function () { return sb.from("profiles").select("*").in("role", ["teacher", "admin"]).order("id"); })])
        .then(function (rs) { return linkTeachers(rs[0].data || [], rs[1].data || []); }).then(function (n) { if (n) extra = t("linked").replace("%", n); }, function () {});
    }).then(function () {
      box.dataset.ok = "1";
      f.innerHTML = '<h3>✓ ' + e(fio) + '</h3><p>' + e(t("created")) + '</p><pre style="background:var(--line);padding:10px 12px;border-radius:10px;font-size:16px;white-space:pre-wrap">' +
        e(t("lg") + ": " + l + "\n" + t("pw") + ": " + pw + "\n" + location.origin + location.pathname) + '</pre>' + (extra ? '<p class="cl-note">' + e(extra) + '</p>' : '') +
        '<div class="cl-act"><button type="button" class="cl-b pri" data-cp="1">' + e(t("copy")) + '</button><button type="button" class="cl-b" data-x="1">' + e(t("close")) + '</button></div>';
    }).catch(function (err) { btn.disabled = false; msg(mm, errText(err), true); });
  };
}
function adminV() {
  var v = $("clv");
  Promise.all([allRows(function () { return sb.from("profiles").select("*").order("full_name").order("id"); }), allRows(function () { return sb.from("subjects").select("*").order("name").order("id"); }), loadSettings(), loadCreds()]).then(function (rs) {
    if (rs[0].error) { v.innerHTML = '<div class="card"><p class="bad">' + e(rs[0].error.message) + '</p></div>'; return; }
    var all = rs[0].data || [], ss = rs[1].data || [];
    var staff = all.filter(function (u) { return !u.blocked && (u.role === "teacher" || u.role === "admin"); });
    var studs = all.filter(function (u) { return !u.blocked && u.role === "student"; });
    var pend = all.filter(function (u) { return !u.blocked && u.role === "pending"; });
    var gone = all.filter(function (u) { return u.blocked; });
    function tOpts(sel) { return '<option value="">—</option>' + staff.map(function (u) { return '<option value="' + u.id + '"' + (u.id === sel ? " selected" : "") + '>' + e(u.full_name || u.login) + '</option>'; }).join(""); }
    function roleSel(u, list) { return '<select data-f="role"' + (u.id === ME.id ? " disabled" : "") + '>' + list.map(function (r) { return '<option value="' + r + '"' + (u.role === r ? " selected" : "") + '>' + e(t("role")[r]) + '</option>'; }).join("") + '</select>'; }
    function acts(u) {
      return '<td style="white-space:nowrap"><button class="cl-b pri" data-sv="1">' + e(t("save")) + '</button> <button class="cl-b" data-pw="1" title="' + e(t("pwBtn")) + '">🔑</button>' +
        (u.id === ME.id ? '' : ' <button class="cl-b dng" data-del="1" title="' + e(t("delUser")) + '">🗑 ' + e(t("delUser")) + '</button>') + '</td>';
    }
    function srch(u) { return e(((u.full_name || "") + " " + (u.login || "") + " " + (u.grp || "") + " " + (u.spec || "")).toLowerCase()); }
    function nm(u) { return '<td class="nm l"><input data-f="full_name" value="' + e(u.full_name || "") + '" maxlength="120" style="width:220px"></td><td>' + e(u.login) + '</td><td>' + (CREDS[u.id] ? '<code>' + e(CREDS[u.id].password) + '</code>' : '<span class="sub">—</span>') + '</td>'; }
    function dept(u) { return '<td><select data-f="dept"><option value="">—</option>' + deptOpts(u.dept || "") + '</select></td>'; }
    function grp(u) { return '<td><input data-f="grp" value="' + e(u.grp || "") + '" maxlength="40" style="width:110px"></td>'; }
    function spc(u) { return '<td><select data-f="spec">' + specOpts(u.spec || "") + '</select></td>'; }
    // группы: из студентов
    var GR = {};
    studs.forEach(function (u) { var g = u.grp || ""; if (!g) return; var o = GR[g] || (GR[g] = { n: 0, spec: "", dept: u.dept || "" }); o.n++; if (!o.spec && u.spec) o.spec = u.spec; });
    var SN = {}; ss.forEach(function (x) { if (x.grp) SN[x.grp] = (SN[x.grp] || 0) + 1; });
    function grpSection() {
      var gl = Object.keys(GR).sort(function (a, b) { return a.localeCompare(b, "ru", { numeric: true }); });
      return '<h2>' + e(t("groups")) + ' · ' + gl.length + '</h2>' + (gl.length ? '<div class="jt"><table id="tgr"><tr><th class="nm">' + e(t("grp")) + '</th><th>' + e(t("spec")) + '</th><th>' + e(t("studsN")) + '</th><th>' + e(t("subjN")) + '</th><th></th></tr>' +
        gl.map(function (g) {
          var o = GR[g], sg = schedGroup(g);
          return '<tr data-g="' + e(g) + '"><td class="nm l"><b>' + e(g) + '</b></td><td>' + e(o.spec || (sg ? sg.spec : "—")) + '</td><td>' + o.n + '</td><td>' + (SN[g] || 0) + (sg ? '' : ' <span class="sub" title="' + e(t("grpNoSch")) + '">⚠</span>') + '</td>' +
            '<td style="white-space:nowrap"><button class="cl-b" data-gv="1" title="' + e(t("showGrp")) + '">👁</button> <button class="cl-b pri" data-ga="1">➕ ' + e(t("addToGrpS")) + '</button> ' +
            (sg ? '<button class="cl-b" data-gs="1" title="' + e(t("syncBtn")) + '">🔄 ' + e(t("syncBtnS")) + '</button> ' : '') + '<button class="cl-b" data-gx="1">⬇ ' + e(t("vedBtn")) + '</button></td></tr>';
        }).join("") + '</table></div><p class="cl-msg" id="mgr"></p>' : '<p class="sub">' + e(t("noGroups")) + '</p>');
    }
    function tbl(id, head, rows) { return '<div class="jt"><table id="' + id + '" class="cl-ut"><tr>' + head.map(function (h, i) { return '<th' + (i ? '' : ' class="nm"') + '>' + e(h) + '</th>'; }).join("") + '<th></th></tr>' + rows + '</table></div>'; }
    var bkOld = !SET.backup || !SET.backup.at || (Date.now() - new Date(SET.backup.at).getTime()) > 7 * 864e5;
    var h = '<div class="cl-tabs" id="atabs">' + ADM_TABS.map(function (x) { return '<button type="button" class="cl-b' + (ADMTAB === x[0] ? " on" : "") + '" data-tab="' + x[0] + '">' + x[1] + ' ' + e(t(x[2])) + '</button>'; }).join("") + '</div>' +
      (bkOld ? '<div class="card cl-warn" style="margin-bottom:12px"><p>' + e(SET.backup && SET.backup.at ? t("bkOld").replace("%", fdate(String(SET.backup.at).slice(0, 10))) : t("bkNever")) + '</p><div class="cl-act"><button type="button" class="cl-b pri" data-bk="1">⬇ ' + e(t("bkBtn")) + '</button></div></div>' : '') +
      '<div class="adm-t" data-tab="people">' + (SET.ok ? '' : '<div class="card cl-warn"><p>' + e(t("needSql")) + '</p></div>') +
      '<div class="cl-bar"><button class="cl-b pri" data-nu="staff">➕ ' + e(t("addStaff")) + '</button><button class="cl-b pri" data-nu="student">➕ ' + e(t("addStud")) + '</button><button class="cl-b pri" data-ng="1">👥 ' + e(t("addGroup")) + '</button><button class="cl-b pri" data-cr="1">🔐 ' + e(t("credT")) + '</button>' + (SCH() ? '<button class="cl-b pri" data-nt="1">👨‍🏫 ' + e(t("tchBtn")) + '</button>' : '') + '</div>' +
      '<input class="cl-in" id="uq" placeholder="🔍 ' + e(t("findU")) + '" value="' + e(AQ) + '" style="max-width:420px">' +
      grpSection() +
      '<h2>' + e(t("staff")) + ' · ' + staff.length + '</h2>' +
      (staff.length ? tbl("tst", [t("fio"), t("lg"), t("pw"), t("roleL"), t("dept")], staff.map(function (u) { return '<tr data-u="' + u.id + '" data-q="' + srch(u) + '">' + nm(u) + '<td>' + roleSel(u, ["teacher", "admin"]) + '</td>' + dept(u) + acts(u) + '</tr>'; }).join("")) : '<p class="sub">' + e(t("empty")) + '</p>') +
      '<h2>' + e(t("students")) + ' · ' + studs.length + '</h2>' +
      (studs.length ? tbl("tsd", [t("fio"), t("lg"), t("pw"), t("grp"), t("spec"), t("dept")], studs.map(function (u) { return '<tr data-u="' + u.id + '" data-q="' + srch(u) + '">' + nm(u) + grp(u) + spc(u) + dept(u) + acts(u) + '</tr>'; }).join("")) : '<p class="sub">' + e(t("empty")) + '</p>') +
      (pend.length ? '<h2>' + e(t("pendingL")) + ' · ' + pend.length + '</h2>' + tbl("tpn", [t("fio"), t("lg"), t("pw"), t("roleL"), t("grp"), t("dept")], pend.map(function (u) { return '<tr data-u="' + u.id + '" data-q="' + srch(u) + '" class="warn">' + nm(u) + '<td>' + roleSel(u, ["pending", "student", "teacher", "admin"]) + '</td>' + grp(u) + dept(u) + acts(u) + '</tr>'; }).join("")) : '') +
      (gone.length ? '<details class="card" style="margin-top:18px"><summary style="cursor:pointer;font-weight:700">' + e(t("removed")) + ' · ' + gone.length + '</summary><div class="jt" style="margin-top:8px"><table>' +
        gone.map(function (u) { return '<tr data-u="' + u.id + '" data-q="' + srch(u) + '"><td class="nm l">' + e(u.full_name || "") + '</td><td>' + e(u.login) + '</td><td>' + e(t("role")[u.role] || u.role) + (u.grp ? ' · ' + e(u.grp) : '') + '</td><td><button class="cl-b pri" data-res="1">' + e(t("restore")) + '</button></td></tr>'; }).join("") + '</table></div></details>' : '');
    h += '</div><div class="adm-t" data-tab="settings">';
    // разрешения
    var ps = permsFor("student"), pt = permsFor("teacher"), L = t("sec");
    h += '<h2>' + e(t("perms")) + '</h2><p class="sub">' + e(t("permsSub")) + '</p><div class="jt"><table class="cl-perm" id="tperm"><tr><th class="nm">' + e(t("section")) + '</th><th>' + e(t("permStud")) + '</th><th>' + e(t("permTch")) + '</th></tr>' +
      SECS.map(function (k) {
        return '<tr><td class="nm l">' + e(L[k] || k) + '</td><td>' + (k === "subj" ? '—' : '<input type="checkbox" data-pr="student|' + k + '"' + (ps.indexOf(k) > -1 ? " checked" : "") + '>') + '</td><td><input type="checkbox" data-pr="teacher|' + k + '"' + (pt.indexOf(k) > -1 ? " checked" : "") + '></td></tr>';
      }).join("") + '</table></div><div class="cl-act"><button class="cl-b pri" id="bperm">' + e(t("save")) + '</button></div><p class="cl-msg" id="mperm"></p>';
    // резервные копии, место для файлов, журнал изменений
    h += '<h2>' + e(t("bkT")) + '</h2><div class="card cl-f"><p class="cl-note">' + e(SET.backup && SET.backup.at ? t("bkLast").replace("%1", ftime(SET.backup.at)).replace("%2", SET.backup.rows || 0) : t("bkNever")) + '</p>' +
      '<p class="cl-note">' + e(t("bkHint")) + '</p><div class="cl-act"><button type="button" class="cl-b pri" data-bk="1">⬇ ' + e(t("bkBtn")) + '</button><button type="button" class="cl-b" id="brs">⬆ ' + e(t("rsBtn")) + '</button></div><p class="cl-msg" id="mbk"></p></div>' +
      '<h2>' + e(t("stT")) + '</h2><div class="card cl-f"><div id="stinfo"><p class="sub">' + e(t("loading")) + '</p></div>' +
      '<div class="row" style="gap:8px;align-items:center">' + e(t("clOlder")) + ' <select class="cl-in" id="clm" style="width:auto"><option value="3">3</option><option value="6" selected>6</option><option value="12">12</option></select> ' + e(t("months")) +
      ' <button type="button" class="cl-b dng" id="bcl">🗑 ' + e(t("clBtn")) + '</button></div><p class="cl-note">' + e(t("vidMax")) + '</p><p class="cl-msg" id="mcl"></p></div>' +
      '<h2>' + e(t("logT")) + '</h2><div class="card cl-f"><p class="cl-note">' + e(t("logHint")) + '</p><div class="cl-act"><button type="button" class="cl-b pri" id="blog">🕘 ' + e(t("logBtn")) + '</button></div></div>';
    h += '</div><div class="adm-t" data-tab="study">';
    // специальности
    h += '<h2>' + e(t("specs")) + '</h2><p class="sub">' + e(t("specsSub")) + '</p><div class="card cl-f" id="spc">' +
      specList().map(function (x) { return '<div class="row" style="gap:8px;flex-wrap:nowrap"><input class="cl-in" data-sp="1" data-old="' + e(x) + '" value="' + e(x) + '" maxlength="120" style="flex:1"><button type="button" class="cl-b dng" data-spx="1">✕</button></div>'; }).join("") +
      '<div class="cl-act"><button type="button" class="cl-b" id="bspa">' + e(t("addSpec")) + '</button><button type="button" class="cl-b pri" id="bsps">' + e(t("save")) + '</button></div><p class="cl-msg" id="msps"></p></div>';
    // семестр
    var si = semInfo();
    h += '<h2>' + e(t("sem")) + '</h2><div class="card cl-f"><label>' + e(t("semStart")) + ' <input type="date" class="cl-in" id="semd" value="' + e(SET.sem || "") + '" style="width:auto"></label>' +
      '<p class="cl-note" id="semh">' + e(si ? t("semHint").replace("%1", fdate(si.r1)).replace("%2", fdate(si.r2)) : t("semNone")) + '</p><div class="cl-act"><button class="cl-b pri" id="bsem">' + e(t("save")) + '</button></div><p class="cl-msg" id="msem"></p></div>';
    // предметы
    h += '<h2>' + e(t("subjects")) + '</h2><form class="card cl-f" id="fsb" style="margin-bottom:14px"><div class="row" style="gap:8px"><input class="cl-in" name="n" placeholder="' + e(t("title")) + '" maxlength="200" required style="flex:2 1 200px"><select class="cl-in" name="d" style="flex:1 1 160px">' + deptOpts(1) + '</select><select class="cl-in" name="tc" style="flex:1 1 160px">' + tOpts() + '</select><button class="cl-b pri">' + e(t("addSubj")) + '</button></div><p class="cl-msg" id="msb"></p></form>' +
      '<input class="cl-in" id="sq" placeholder="🔍 ' + e(t("findS")) + '" style="max-width:420px">' +
      '<div class="jt"><table id="stbl"><tr><th class="nm">' + e(t("subject")) + '</th><th>' + e(t("grp")) + '</th><th>' + e(t("dept")) + '</th><th>' + e(t("teacher")) + '</th><th></th></tr>' +
      ss.map(function (s) { return '<tr data-s="' + s.id + '" data-sq="' + e((s.name + " " + (s.grp || "") + " " + (s.teachers || []).join(" ")).toLowerCase()) + '"><td class="nm l"><input data-f="name" value="' + e(s.name) + '" style="width:220px"></td><td>' + e(s.grp || "—") + '</td><td><select data-f="dept">' + deptOpts(s.dept) + '</select></td><td><select data-f="teacher_id">' + tOpts(s.teacher_id) + '</select></td><td><button class="cl-b pri" data-ss="1">' + e(t("save")) + '</button> <button class="cl-b dng" data-sd="1">✕</button></td></tr>'; }).join("") + '</table></div>';
    h += examsSection();
    h += '</div>' + ADM_EXTRA.map(function (f) { return f(all, ss); }).join("");
    v.innerHTML = h;
    function showTab(tb) {
      ADMTAB = tb;
      [].forEach.call(v.querySelectorAll(".adm-t"), function (x) { x.hidden = x.dataset.tab !== tb; });
      [].forEach.call(v.querySelectorAll("#atabs [data-tab]"), function (b) { b.classList.toggle("on", b.dataset.tab === tb); });
      ADM_BIND.forEach(function (f) { f(tb, all, ss); });
    }
    $("atabs").onclick = function (ev) { var b = ev.target.closest && ev.target.closest("[data-tab]"); if (b) showTab(b.dataset.tab); };
    [].forEach.call(v.querySelectorAll("[data-bk]"), function (b) {
      b.onclick = function () {
        var m = $("mbk"); b.disabled = true;
        if (ADMTAB !== "settings") showTab("settings");
        backupDl(function (x) { msg($("mbk"), x); }).then(function (r) { b.disabled = false; msg($("mbk"), t("bkDone").replace("%", r.rows)); }, function (err) { b.disabled = false; msg($("mbk"), errText(err), true); });
      };
    });
    $("brs").onclick = restoreDlg;
    $("bcl").onclick = function () { cleanChat(+$("clm").value, $("mcl")).then(function () { storageInfo($("stinfo")); }); };
    $("blog").onclick = function () { loadPeople().then(function () { gradeLogDlg(null); }); };
    storageInfo($("stinfo"));
    bindExams(all, ss);
    showTab(ADMTAB);

    function vals(tr) {
      var o = {};
      [].forEach.call(tr.querySelectorAll("[data-f]"), function (el) {
        if (el.disabled) return;
        var x = el.value.trim(), k = el.dataset.f;
        if (k === "full_name" && !x) return;
        o[k] = x === "" ? null : (k === "dept" ? +x : x);
      });
      return o;
    }
    function flash(btn, r) { var l0 = btn.dataset.l0 || btn.textContent; btn.dataset.l0 = l0; btn.textContent = r && r.error ? "⚠ " + errText(r.error) : "✓"; setTimeout(function () { btn.textContent = l0; }, r && r.error ? 4000 : 1500); }
    function filt() { var q = AQ.trim().toLowerCase(); [].forEach.call(v.querySelectorAll("tr[data-u]"), function (tr) { tr.style.display = !q || tr.dataset.q.indexOf(q) > -1 ? "" : "none"; }); }
    $("uq").oninput = function () { AQ = this.value; filt(); }; filt();
    v.onclick = function (ev) {
      var el = ev.target.closest ? ev.target.closest("button") : null; if (!el) return;
      var d = el.dataset, tr = el.closest("tr"), id = tr && tr.dataset.u, u = id && all.filter(function (x) { return x.id === id; })[0];
      if (d.nu) return userDlg(d.nu);
      if (d.ng) return groupAddDlg(all);
      if (d.nt) return teachersDlg(all);
      if (d.cr) return credsDlg(all);
      var gtr = el.closest("tr[data-g]");
      if (gtr) {
        var g = gtr.dataset.g, o = GR[g] || {};
        if (d.gv) { AQ = g; $("uq").value = g; filt(); var tsd = $("tsd"); if (tsd) tsd.scrollIntoView({ behavior: "smooth", block: "start" }); }
        if (d.ga) groupAddDlg(all, { grp: g, spec: o.spec || "", dept: o.dept || "" });
        if (d.gs) { el.disabled = true; msg($("mgr"), t("syncing")); syncGroup(g, o.dept ? +o.dept : null).then(function (x) { msg($("mgr"), g + ": " + syncText(x)); setTimeout(adminV, 1500); }, function (err) { el.disabled = false; msg($("mgr"), errText4(err), true); }); }
        if (d.gx) groupSheet(g).catch(function (err) { msg($("mgr"), errText4(err), true); });
        return;
      }
      if (!u) return;
      var name = u.full_name || u.login;
      if (d.sv) {
        var o = vals(tr), wasRole = u.role;
        if ("spec" in o && (o.spec || null) === (u.spec || null)) delete o.spec;
        sb.from("profiles").update(o).eq("id", id).then(function (r) {
          flash(el, r);
          if (!r.error) {
            var wasGrp = u.grp; Object.assign(u, o); if (id === ME.id) loadMe(); if (o.role && o.role !== wasRole) setTimeout(adminV, 600);
            if (u.role === "student" && o.grp && o.grp !== wasGrp) syncGroup(o.grp, u.dept).then(function (x) { if (!x.noSched) setTimeout(adminV, 300); }, function () {});
          }
        });
      }
      if (d.pw) {
        var np = prompt(t("pwSetQ").replace("%", name), genPw());
        if (np == null) return;
        if (np.trim().length < 8) return alert(t("pwShort"));
        setPassword(u, np.trim()).then(function () { alert(t("pwOk") + "\n" + t("lg") + ": " + u.login + "\n" + t("pw") + ": " + np.trim()); adminV(); }, function (err) { alert(errText(err)); });
      }
      if (d.del && confirm(t("delUserQ").replace("%", name))) rpc("mf_admin_set_blocked", { p_id: id, p_blocked: true }).then(adminV, function (err) { alert(errText(err)); });
      if (d.res) rpc("mf_admin_set_blocked", { p_id: id, p_blocked: false }).then(adminV, function (err) { alert(errText(err)); });
    };
    $("bperm").onclick = function () {
      var val = { student: [], teacher: [] };
      [].forEach.call(v.querySelectorAll("[data-pr]"), function (c) { if (c.checked) { var a = c.dataset.pr.split("|"); val[a[0]].push(a[1]); } });
      sb.from("mf_settings").upsert({ key: "perms", value: val, updated_at: new Date().toISOString() }).then(function (r) {
        if (r.error) return msg($("mperm"), errText(r.error), true);
        SET.perms = val; LAST = who(); msg($("mperm"), t("saved"));
      });
    };
    $("bsem").onclick = function () {
      var d = $("semd").value, q = d ? sb.from("mf_settings").upsert({ key: "semester", value: { start: d }, updated_at: new Date().toISOString() }) : sb.from("mf_settings").delete().eq("key", "semester");
      q.then(function (r) {
        if (r.error) return msg($("msem"), errText(r.error), true);
        SET.sem = d || null; var s2 = semInfo();
        $("semh").textContent = s2 ? t("semHint").replace("%1", fdate(s2.r1)).replace("%2", fdate(s2.r2)) : t("semNone");
        msg($("msem"), t("saved"));
      });
    };
    $("spc").onclick = function (ev) { if (ev.target.dataset && ev.target.dataset.spx) ev.target.parentNode.remove(); };
    $("bspa").onclick = function () {
      this.parentNode.insertAdjacentHTML("beforebegin", '<div class="row" style="gap:8px;flex-wrap:nowrap"><input class="cl-in" data-sp="1" data-old="" value="" maxlength="120" style="flex:1" placeholder="1-00 00 00 — ' + e(t("title")) + '"><button type="button" class="cl-b dng" data-spx="1">✕</button></div>');
      var ins = $("spc").querySelectorAll("[data-sp]"); ins[ins.length - 1].focus();
    };
    $("bsps").onclick = function () {
      var list = [], ren = [], seen = {};
      [].forEach.call($("spc").querySelectorAll("[data-sp]"), function (el) {
        var v = el.value.replace(/\s+/g, " ").trim(), o = el.dataset.old;
        if (!v || seen[v]) return; seen[v] = 1; list.push(v);
        if (o && o !== v) ren.push([o, v]);
      });
      sb.from("mf_settings").upsert({ key: "specs", value: { list: list }, updated_at: new Date().toISOString() }).then(function (r) {
        if (r.error) throw r.error;
        SET.specs = list;
        // переименованную специальность меняем и у студентов
        return Promise.all(ren.map(function (x) { return sb.from("profiles").update({ spec: x[1] }).eq("spec", x[0]); }));
      }).then(function () { msg($("msps"), t("saved")); setTimeout(adminV, 700); }, function (err) { msg($("msps"), errText(err), true); });
    };
    $("sq").oninput = function () { var q = this.value.trim().toLowerCase(); [].forEach.call($("stbl").querySelectorAll("tr[data-sq]"), function (tr) { tr.style.display = !q || tr.dataset.sq.indexOf(q) > -1 ? "" : "none"; }); };
    // предметы из расписания сами привязываются к преподавателям, у которых уже есть аккаунт
    linkTeachers(ss, staff).then(function (n) { if (n && $("mgr")) msg($("mgr"), t("linked").replace("%", n)); }, function () {});
    $("stbl").onclick = function (ev) {
      var d = ev.target.dataset || {}, tr = ev.target.closest("tr"); if (!tr) return;
      if (d.ss) sb.from("subjects").update(vals(tr)).eq("id", tr.dataset.s).then(function (r) { flash(ev.target, r); });
      if (d.sd && confirm(t("delQ"))) sb.from("subjects").delete().eq("id", tr.dataset.s).then(adminV);
    };
    $("fsb").onsubmit = function (ev) {
      ev.preventDefault(); var f = ev.target;
      sb.from("subjects").insert({ name: f.n.value.trim(), dept: +f.d.value, teacher_id: f.tc.value || null }).then(function (r) { r.error ? fail($("msb"), r.error) : adminV(); });
    };
  });
}

/* ---------- журнал занятия и посещаемость ---------- */
var AT_ST = ["p", "a", "l", "e"];
function atLabel(k) { return t("atS")[k]; }
function slotName(i) { var sc = SCH(); return (i + 1) + " " + t("pairS") + (sc && sc.slots[i] ? " · " + sc.slots[i].replace("-", "–") : ""); }
function slotOpts(sel) { var sc = SCH(), n = sc ? sc.slots.length : 8, h = ""; for (var i = 0; i < n; i++) h += '<option value="' + i + '"' + (i === sel ? " selected" : "") + '>' + e(slotName(i)) + '</option>'; return h; }
// пары этой группы и предмета в расписании на день недели (0 — понедельник)
function lessonSlots(s, dow) {
  var sc = SCH(), sg = s && s.grp ? schedGroup(s.grp) : null; if (!sc || !sg) return [];
  var k = nkey(s.name);
  return sc.lessons.filter(function (l) { var lk = nkey(l.n); return l.d === dow && l.g.indexOf(sg.id) > -1 && lk && (lk === k || lk.indexOf(k) === 0 || k.indexOf(lk) === 0); }).map(function (l) { return l.s; }).sort(function (a, b) { return a - b; });
}
function dowOf(day) { var d = new Date(day + "T12:00:00").getDay(); return d === 0 ? -1 : d - 1; }
function lessonDlg(s, day, slot, onClose) {
  var box = document.createElement("div"); box.className = "mdl";
  box.innerHTML = '<div class="card cl-f" style="max-width:640px;width:100%;max-height:92vh;overflow:auto"><h3>📋 ' + e(s.name) + (s.grp ? ' · ' + e(s.grp) : '') + '</h3>' +
    '<div class="row" style="gap:8px;flex-wrap:wrap"><input type="date" class="cl-in" id="ldd" value="' + e(day) + '" style="width:auto"><select class="cl-in" id="lds" style="width:auto">' + slotOpts(slot) + '</select>' +
    '<button type="button" class="cl-b" id="lall">✓ ' + e(t("atAll")) + '</button></div><p class="cl-note">' + e(t("atHint")) + '</p><p class="cl-msg" id="ldm">' + e(t("loading")) + '</p><div id="ldb"></div>' +
    '<div class="cl-act"><button type="button" class="btn2" style="margin:0" data-x="1">' + e(t("done")) + '</button></div></div>';
  document.body.appendChild(box);
  var ST = [], A = {}, W = {};
  function close() { box.remove(); if (onClose) onClose(); }
  function cur() { return { day: $("ldd").value, slot: +$("lds").value }; }
  function row(p) {
    var a = A[p.id] || "", w = W[p.id];
    return '<tr data-p="' + p.id + '"><td class="nm l">' + e(p.full_name || p.login) + '</td><td style="white-space:nowrap">' +
      AT_ST.map(function (k) { return '<button type="button" class="cl-b at-b ' + k + (a === k ? " on" : "") + '" data-at="' + k + '" title="' + e(t("atL")[k]) + '">' + e(atLabel(k)) + '</button>'; }).join(" ") +
      '</td><td><input type="number" min="0" max="10" step="0.5" inputmode="decimal" data-w="1" value="' + (w != null ? w : "") + '" style="width:64px"></td></tr>';
  }
  function draw() {
    $("ldb").innerHTML = ST.length ? '<div class="jt"><table><tr><th class="nm">' + e(t("st")) + '</th><th>' + e(t("atT")) + '</th><th>' + e(t("dayS")) + '</th></tr>' + ST.map(row).join("") + '</table></div>' : '<p class="sub">' + e(t("empty")) + '</p>';
  }
  function load() {
    var c = cur(); msg($("ldm"), t("loading"));
    Promise.all([
      sb.from("enrollments").select("student_id, profiles(id, full_name, login, grp, blocked)").eq("subject_id", s.id),
      sb.from("mf_attendance").select("*").eq("subject_id", s.id).eq("day", c.day).eq("slot", c.slot),
      sb.from("grades").select("*").eq("subject_id", s.id).eq("kind", "w").eq("day", c.day)
    ]).then(function (rs) {
      if (rs[1].error) return msg($("ldm"), needSql(rs[1].error) ? t("needSql7") : errText(rs[1].error), true);
      ST = (rs[0].data || []).map(function (x) { return x.profiles; }).filter(function (p) { return p && !p.blocked; }).sort(function (a, b) { return (a.full_name || "").localeCompare(b.full_name || ""); });
      A = {}; (rs[1].data || []).forEach(function (x) { A[x.student_id] = x.status; });
      W = {}; (rs[2].data || []).forEach(function (x) { W[x.student_id] = +x.value; });
      msg($("ldm"), ""); draw();
    });
  }
  function setAt(pid, k) {
    var c = cur(), row0 = { subject_id: s.id, student_id: pid, day: c.day, slot: c.slot };
    var p = A[pid] === k ? sb.from("mf_attendance").delete().match(row0) : sb.from("mf_attendance").upsert(Object.assign({ status: k }, row0));
    return p.then(function (r) { if (r.error) throw r.error; if (A[pid] === k) delete A[pid]; else A[pid] = k; });
  }
  box.onclick = function (ev) {
    var b = ev.target.closest ? ev.target.closest("button") : null, d = b ? b.dataset : {};
    if (ev.target === box || d.x) return close();
    if (d.at) {
      var tr = b.closest("tr"), pid = tr.dataset.p;
      setAt(pid, d.at).then(function () { tr.outerHTML = row(ST.filter(function (p) { return p.id === pid; })[0]); msg($("ldm"), ""); }, function (err) { msg($("ldm"), errText(err), true); });
    }
    if (b && b.id === "lall") {
      var c = cur(), rows = ST.filter(function (p) { return !A[p.id]; }).map(function (p) { return { subject_id: s.id, student_id: p.id, day: c.day, slot: c.slot, status: "p" }; });
      if (!rows.length) return;
      sb.from("mf_attendance").upsert(rows).then(function (r) { if (r.error) return msg($("ldm"), errText(r.error), true); rows.forEach(function (x) { A[x.student_id] = "p"; }); draw(); });
    }
  };
  box.onchange = function (ev) {
    var el = ev.target;
    if (el.id === "ldd" || el.id === "lds") return load();
    if (!el.dataset || !el.dataset.w) return;
    var pid = el.closest("tr").dataset.p, c = cur(), raw = el.value.trim(), val = raw === "" ? null : +raw;
    el.className = "";
    if (val != null && (isNaN(val) || val < 0 || val > 10)) { el.className = "er"; return; }
    var row0 = { subject_id: s.id, student_id: pid, kind: "w", day: c.day };
    (val == null ? sb.from("grades").delete().match(row0) : sb.from("grades").upsert(Object.assign({ value: val }, row0))).then(function (r) {
      if (r.error) { el.className = "er"; el.title = r.error.message; return; }
      el.className = "sv"; if (val == null) delete W[pid]; else W[pid] = val;
    });
  };
  load();
}

/* ---------- личное расписание ---------- */
function myLessons(dow) {
  var sc = SCH(); if (!sc || !ME || dow < 0) return [];
  var out = [];
  if (ME.role === "student") {
    var sg = schedGroup(ME.grp); if (!sg) return [];
    out = sc.lessons.filter(function (l) { return l.d === dow && l.g.indexOf(sg.id) > -1; });
  } else {
    var k = tkey(ME.full_name); if (!k) return [];
    out = sc.lessons.filter(function (l) { return l.d === dow && splitTeachers(l.t).some(function (n) { return tkey(n) === k; }); });
  }
  return out.slice().sort(function (a, b) { return a.s - b.s; });
}
var SUBJ_CACHE = null;
function subjCache() {
  if (SUBJ_CACHE) return Promise.resolve(SUBJ_CACHE);
  return fetchAll(function () { return sb.from("subjects").select("*").order("id"); }).then(function (d) { SUBJ_CACHE = d; setTimeout(function () { SUBJ_CACHE = null; }, 60000); return d; });
}
function findSubject(list, grp, name) {
  var k = nkey(name);
  return list.filter(function (s) { if (!s.grp || (s.grp !== grp && gkey(s.grp) !== gkey(grp))) return false; var sk = nkey(s.name); return sk === k || sk.indexOf(k) === 0 || k.indexOf(sk) === 0; })[0] || null;
}
function todayCard(el) {
  var now = new Date(), dow = now.getDay() - 1, sc = SCH();
  var ls = myLessons(dow), teach = ME.role !== "student";
  if (!sc || (!ls.length && dow < 0)) { el.innerHTML = ""; return; }
  var hm = now.getHours() * 60 + now.getMinutes();
  function st(i) { var p = String(sc.slots[i] || "").split("-"), a = p[0].split(":"), b = (p[1] || "").split(":"); return { a: +a[0] * 60 + +a[1], b: +b[0] * 60 + +b[1] }; }
  el.innerHTML = '<div class="card" style="margin-bottom:14px"><h3>📅 ' + e(t("myToday")) + '</h3>' + (ls.length ? ls.map(function (l) {
    var tm = st(l.s), now2 = hm >= tm.a && hm <= tm.b;
    return '<div class="ls" style="display:flex;gap:10px;align-items:flex-start;padding:6px 0;border-top:1px solid var(--line)"><span class="tm" style="min-width:92px;font-weight:600">' + e(String(sc.slots[l.s]).replace("-", "–")) + '</span><div style="flex:1"><b>' + e(l.n) + '</b>' +
      (l.y ? ' <span class="tag">' + e((window.T && T[X.lang()].ty[l.y]) || l.y) + '</span>' : '') + (now2 ? ' <span class="tag" style="background:#047857">' + e(t("nowS")) + '</span>' : '') +
      '<p class="sub" style="margin:2px 0 0">' + e(teach ? l.g.join(", ") : l.t) + (l.r ? ' · ' + e(t("roomS")) + ' ' + e(l.r) : '') + '</p>' +
      (teach ? '<div class="cl-act" style="margin-top:4px">' + l.g.map(function (g) { return '<button type="button" class="cl-b" data-lj="1" data-g="' + e(g) + '" data-n="' + e(l.n) + '" data-s="' + l.s + '">📋 ' + e(t("ljBtn")) + (l.g.length > 1 ? ' · ' + e(g) : '') + '</button>'; }).join(" ") + '</div>' : '') +
      '</div></div>';
  }).join("") : '<p class="sub">' + e(dow < 0 ? t("sunday") : t("noLessons")) + '</p>') + '</div>';
  el.onclick = function (ev) {
    var b = ev.target.closest ? ev.target.closest("[data-lj]") : null; if (!b) return;
    b.disabled = true;
    subjCache().then(function (list) {
      b.disabled = false;
      var s = findSubject(list, b.dataset.g, b.dataset.n);
      if (!s) return alert(t("noSubjLesson").replace("%", b.dataset.g));
      lessonDlg(s, today(), +b.dataset.s);
    }, function (err) { b.disabled = false; alert(errText(err)); });
  };
}
// студенту на странице «Сегодня» сразу выбрана его группа
function rememberGroup() {
  if (!ME || ME.role !== "student" || !ME.grp) return;
  var sg = schedGroup(ME.grp);
  if (sg) { try { localStorage.setItem("mygrp", JSON.stringify(sg.id)); } catch (x) {} }
}

/* ---------- расписание сессии ---------- */
function examKind(k) { return k === "rx" ? t("rx") : t("ex"); }
function fdt(iso) { var d = new Date(iso); return fdate(ymd(d)) + " " + ("0" + d.getHours()).slice(-2) + ":" + ("0" + d.getMinutes()).slice(-2); }
function examsSection() {
  return '<h2>' + e(t("exT")) + '</h2><p class="sub">' + e(t("exSub")) + '</p><form class="card cl-f" id="fex"><div class="row" style="gap:8px;flex-wrap:wrap">' +
    '<select class="cl-in" name="g" required style="flex:1 1 140px"></select><select class="cl-in" name="s" style="flex:2 1 220px"></select>' +
    '<select class="cl-in" name="k" style="flex:1 1 120px"><option value="ex">' + e(t("ex")) + '</option><option value="rx">' + e(t("rx")) + '</option></select></div>' +
    '<div class="row" style="gap:8px;flex-wrap:wrap"><input class="cl-in" type="datetime-local" name="at" required style="flex:1 1 200px"><input class="cl-in" name="r" placeholder="' + e(t("roomS")) + '" maxlength="40" style="flex:1 1 90px">' +
    '<input class="cl-in" name="tc" placeholder="' + e(t("exTeach")) + '" maxlength="200" style="flex:2 1 200px"></div><input class="cl-in" name="nt" placeholder="' + e(t("exNote")) + '" maxlength="300">' +
    '<div class="cl-act"><button class="cl-b pri">' + e(t("exAdd")) + '</button><button type="button" class="cl-b" id="bexcsv">⬇ ' + e(t("dlCsv")) + '</button></div><p class="cl-msg" id="mex"></p></form><div id="exlist"></div>';
}
function bindExams(all, ss) {
  var f = $("fex"); if (!f) return;
  var groups = {}; all.forEach(function (u) { if (u.role === "student" && u.grp && !u.blocked) groups[u.grp] = 1; }); ss.forEach(function (s) { if (s.grp) groups[s.grp] = 1; });
  var gl = Object.keys(groups).sort(function (a, b) { return a.localeCompare(b, "ru", { numeric: true }); });
  f.g.innerHTML = '<option value="">' + e(t("pickGrp")) + '</option>' + gl.map(function (g) { return '<option value="' + e(g) + '">' + e(g) + '</option>'; }).join("");
  function subjOpts() {
    var g = f.g.value, list = ss.filter(function (s) { return s.grp === g; });
    f.s.innerHTML = '<option value="">' + e(t("subject")) + '</option>' + list.map(function (s) { return '<option value="' + s.id + '">' + e(s.name) + '</option>'; }).join("");
  }
  f.g.onchange = subjOpts; subjOpts();
  f.s.onchange = function () { var s = ss.filter(function (x) { return String(x.id) === f.s.value; })[0]; if (s && !f.tc.value) f.tc.value = (s.teachers || []).join(", "); };
  var EX = [];
  function list() {
    sb.from("mf_exams").select("*").order("at").then(function (r) {
      if (r.error) { $("exlist").innerHTML = '<p class="sub">' + e(needSql(r.error) ? t("needSql7") : errText(r.error)) + '</p>'; return; }
      EX = r.data || [];
      $("exlist").innerHTML = EX.length ? '<div class="jt"><table><tr><th>' + e(t("dateL")) + '</th><th>' + e(t("grp")) + '</th><th class="nm">' + e(t("subject")) + '</th><th></th><th>' + e(t("roomS")) + '</th><th>' + e(t("exTeach")) + '</th><th></th></tr>' +
        EX.map(function (x) { var past = new Date(x.at) < new Date(); return '<tr data-ex="' + x.id + '"' + (past ? ' style="opacity:.55"' : '') + '><td>' + e(fdt(x.at)) + '</td><td>' + e(x.grp) + '</td><td class="nm l">' + e(x.subject_name) + (x.note ? '<div class="sub">' + e(x.note) + '</div>' : '') + '</td><td>' + e(examKind(x.kind)) + '</td><td>' + e(x.room || "") + '</td><td class="l">' + e(x.teacher || "") + '</td><td><button type="button" class="cl-b dng" data-exd="1">✕</button></td></tr>'; }).join("") + '</table></div>' : '<p class="sub">' + e(t("exNone")) + '</p>';
    });
  }
  f.onsubmit = function (ev) {
    ev.preventDefault();
    var s = ss.filter(function (x) { return String(x.id) === f.s.value; })[0];
    if (!f.g.value || !s || !f.at.value) return msg($("mex"), t("exNeed"), true);
    sb.from("mf_exams").insert({ grp: f.g.value, subject_id: s.id, subject_name: s.name, kind: f.k.value, at: new Date(f.at.value).toISOString(), room: f.r.value.trim() || null, teacher: f.tc.value.trim() || null, note: f.nt.value.trim() || null }).then(function (r) {
      if (r.error) return msg($("mex"), needSql(r.error) ? t("needSql7") : errText(r.error), true);
      msg($("mex"), t("saved")); f.nt.value = ""; list();
    });
  };
  $("exlist").onclick = function (ev) {
    var b = ev.target.closest && ev.target.closest("[data-exd]"); if (!b || !confirm(t("delQ"))) return;
    sb.from("mf_exams").delete().eq("id", +b.closest("tr").dataset.ex).then(list);
  };
  $("bexcsv").onclick = function () { csvDl([[t("dateL"), t("grp"), t("subject"), "", t("roomS"), t("exTeach"), t("exNote")]].concat(EX.map(function (x) { return [fdt(x.at), x.grp, x.subject_name, examKind(x.kind), x.room || "", x.teacher || "", x.note || ""]; })), "sessiya.csv"); };
  list();
}
// «Мои экзамены» в кабинете
function myExams(el) {
  sb.from("mf_exams").select("*").gte("at", new Date(Date.now() - 864e5).toISOString()).order("at").then(function (r) {
    if (r.error || !r.data) { el.innerHTML = ""; return; }
    var k = tkey(ME.full_name), sg = ME.grp ? schedGroup(ME.grp) : null;
    var mine = r.data.filter(function (x) {
      if (ME.role === "student") return x.grp === ME.grp || (sg && x.grp === sg.id);
      return splitTeachers(x.teacher).some(function (n) { return tkey(n) === k; }) || (SUBJ_CACHE || []).some(function (s) { return s.id === x.subject_id && mySubj(s); });
    });
    el.innerHTML = mine.length ? '<div class="card" style="margin-top:14px"><h3>📝 ' + e(t("myExams")) + '</h3>' + mine.map(function (x) {
      return '<div style="padding:6px 0;border-top:1px solid var(--line)"><b>' + e(fdt(x.at)) + '</b> · ' + e(x.subject_name) + ' <span class="tag">' + e(examKind(x.kind)) + '</span><p class="sub" style="margin:2px 0 0">' + e((ME.role === "student" ? "" : x.grp + " · ") + (x.room ? t("roomS") + " " + x.room : "") + (x.teacher && ME.role === "student" ? " · " + x.teacher : "")) + '</p></div>';
    }).join("") + '</div>' : "";
  });
}

/* ---------- панель декана ---------- */
function dashLoad(el, all, ss) {
  el.innerHTML = '<p class="sub">' + e(t("loading")) + '</p>';
  Promise.all([
    fetchAll(function () { return sb.rpc("mf_totals").order("subject_id").order("student_id"); }),
    fetchAll(function () { return sb.rpc("mf_last_entry").order("subject_id"); })
  ]).then(function (rs) {
    var T = rs[0], LE = {}, P = {}, S = {};
    rs[1].forEach(function (x) { LE[x.subject_id] = x.last_at; });
    all.forEach(function (u) { P[u.id] = u; }); ss.forEach(function (s) { S[s.id] = s; });
    var done = T.filter(function (x) { return x.mark; }), cnt = { "5": 0, "4": 0, "3": 0, Fx: 0, F: 0 }, abs = 0, studs = {};
    T.forEach(function (x) { abs += +x.absences || 0; studs[x.student_id] = 1; if (x.mark) cnt[x.mark]++; });
    var avg = done.length ? Math.round(done.reduce(function (a, x) { return a + (+x.total); }, 0) / done.length * 10) / 10 : "—";
    var G = {};
    T.forEach(function (x) {
      var s = S[x.subject_id], g = (s && s.grp) || (P[x.student_id] && P[x.student_id].grp) || "—";
      var o = G[g] || (G[g] = { st: {}, n: 0, sum: 0, c: { "5": 0, "4": 0, "3": 0, Fx: 0, F: 0 }, abs: 0 });
      o.st[x.student_id] = 1; o.abs += +x.absences || 0;
      if (x.mark) { o.n++; o.sum += +x.total; o.c[x.mark]++; }
    });
    var risk = T.filter(function (x) { return x.mark === "Fx" || x.mark === "F" || (+x.absences || 0) >= 4; }).map(function (x) {
      var p = P[x.student_id] || {}, s = S[x.subject_id] || {};
      return { name: p.full_name || p.login || "—", grp: s.grp || p.grp || "", subj: s.name || "", total: x.total, mark: x.mark || "", abs: +x.absences || 0, rx: x.rx };
    }).sort(function (a, b) { return a.grp.localeCompare(b.grp, "ru", { numeric: true }) || a.name.localeCompare(b.name); });
    // преподаватели: последний раз ставили баллы
    var TA = all.filter(function (u) { return live(u) && (u.role === "teacher" || u.role === "admin"); }).map(function (u) {
      var my = ss.filter(function (s) { return s.teacher_id === u.id || (s.teacher_ids || []).indexOf(u.id) > -1; });
      var last = my.reduce(function (m, s) { return LE[s.id] && (!m || LE[s.id] > m) ? LE[s.id] : m; }, null);
      return { u: u, n: my.length, last: last };
    }).filter(function (x) { return x.n > 0; }).sort(function (a, b) { return (a.last || "") < (b.last || "") ? -1 : 1; });
    var old = Date.now() - 14 * 864e5;
    function card(v, l) { return '<div class="card"><b style="font-size:24px">' + v + '</b><span class="sub" style="display:block">' + e(l) + '</span></div>'; }
    var gl = Object.keys(G).sort(function (a, b) { return a.localeCompare(b, "ru", { numeric: true }); });
    el.innerHTML = '<div class="grid" style="grid-template-columns:repeat(auto-fill,minmax(140px,1fr))">' + card(Object.keys(studs).length, t("dStud")) + card(avg, t("dAvg")) + card(cnt["5"] + " / " + cnt["4"] + " / " + cnt["3"], "5 / 4 / 3") + card(cnt.Fx + " / " + cnt.F, "Fx / F") + card(abs, t("dAbs")) + '</div>' +
      '<h2>' + e(t("dGroups")) + '</h2>' + (gl.length ? '<div class="jt"><table><tr><th class="nm">' + e(t("grp")) + '</th><th>' + e(t("studsN")) + '</th><th>' + e(t("dAvg")) + '</th><th>5</th><th>4</th><th>3</th><th>Fx</th><th>F</th><th>' + e(t("dAbs")) + '</th></tr>' +
        gl.map(function (g) { var o = G[g]; return '<tr><td class="nm l"><b>' + e(g) + '</b></td><td>' + Object.keys(o.st).length + '</td><td>' + (o.n ? Math.round(o.sum / o.n * 10) / 10 : "—") + '</td><td>' + o.c["5"] + '</td><td>' + o.c["4"] + '</td><td>' + o.c["3"] + '</td><td>' + (o.c.Fx ? '<b class="bad">' + o.c.Fx + '</b>' : 0) + '</td><td>' + (o.c.F ? '<b class="bad">' + o.c.F + '</b>' : 0) + '</td><td>' + o.abs + '</td></tr>'; }).join("") + '</table></div>' : '<p class="sub">' + e(t("empty")) + '</p>') +
      '<h2>' + e(t("dRisk")) + ' · ' + risk.length + '</h2><p class="sub">' + e(t("dRiskSub")) + '</p>' +
      (risk.length ? '<div class="cl-act"><button type="button" class="cl-b pri" id="brx">⬇ ' + e(t("rxSheet")) + '</button><button type="button" class="cl-b" id="brk">⬇ ' + e(t("dlCsv")) + '</button></div><div class="jt"><table><tr><th class="nm">' + e(t("fio")) + '</th><th>' + e(t("grp")) + '</th><th>' + e(t("subject")) + '</th><th>' + e(t("tot")) + '</th><th>' + e(t("markL")) + '</th><th>' + e(t("dAbs")) + '</th></tr>' +
        risk.slice(0, 300).map(function (x) { return '<tr><td class="nm l">' + e(x.name) + '</td><td>' + e(x.grp) + '</td><td class="l">' + e(x.subj) + '</td><td>' + (x.total == null ? "—" : +x.total) + '</td><td>' + (x.mark ? '<b class="bad">' + e(x.mark) + '</b>' : "") + '</td><td>' + (x.abs >= 4 ? '<b class="bad">' + x.abs + '</b>' : x.abs) + '</td></tr>'; }).join("") + '</table></div>' : '<p class="sub">' + e(t("dRiskNone")) + '</p>') +
      '<h2>' + e(t("dTeach")) + '</h2><p class="sub">' + e(t("dTeachSub")) + '</p>' + (TA.length ? '<div class="jt"><table><tr><th class="nm">' + e(t("teacher")) + '</th><th>' + e(t("subjN")) + '</th><th>' + e(t("dLast")) + '</th></tr>' +
        TA.map(function (x) { var bad = !x.last || new Date(x.last).getTime() < old; return '<tr><td class="nm l">' + e(x.u.full_name || x.u.login) + '</td><td>' + x.n + '</td><td>' + (bad ? '<b class="bad">' : '') + e(x.last ? ftime(x.last) : t("dNever")) + (bad ? '</b>' : '') + '</td></tr>'; }).join("") + '</table></div>' : '<p class="sub">' + e(t("empty")) + '</p>');
    if ($("brx")) $("brx").onclick = function () {
      var rx = risk.filter(function (x) { return x.mark === "Fx" || x.mark === "F"; });
      csvDl([[t("rxSheet")], [t("dateL"), fdate(today())], [], ["№", t("fio"), t("grp"), t("subject"), t("tot"), t("markL"), t("rx"), t("sign")]].concat(rx.map(function (x, i) { return [i + 1, x.name, x.grp, x.subj, x.total == null ? "" : +x.total, x.mark, x.rx == null ? "" : +x.rx, ""]; })), "peresdacha.csv");
    };
    if ($("brk")) $("brk").onclick = function () { csvDl([["№", t("fio"), t("grp"), t("subject"), t("tot"), t("markL"), t("dAbs")]].concat(risk.map(function (x, i) { return [i + 1, x.name, x.grp, x.subj, x.total == null ? "" : +x.total, x.mark, x.abs]; })), "zona-riska.csv"); };
  }).catch(function (err) { el.innerHTML = '<p class="sub">' + e(needSql(err) ? t("needSql7") : errText(err)) + '</p>'; });
}
ADM_TABS.splice(2, 0, ["stats", "📊", "tabStats"]);
ADM_EXTRA.push(function () { return '<div class="adm-t" data-tab="stats" hidden><h2>' + e(t("tabStats")) + '</h2><div id="dash"></div></div>'; });
ADM_BIND.push(function (tb, all, ss) { if (tb === "stats" && $("dash") && !$("dash").dataset.done) { $("dash").dataset.done = "1"; dashLoad($("dash"), all, ss); } });

/* ---------- запуск ---------- */
var LAST = null;
function who() { return ME ? ME.id + ME.role + (MFA_NEED ? "m" : "") + JSON.stringify(SET.perms || "") : ""; }
function unlock() { document.documentElement.classList.remove("mf-lock"); }
window.MFC = { nav: nav, view: view, bind: bind };
// Охрана страниц: без входа — только форма входа, после входа — только разрешённые разделы.
var baseRender = window.render;
if (typeof baseRender === "function") window.render = function () {
  if (!READY) {
    unlock(); baseRender();
    // библиотека Supabase не загрузилась (нет интернета) — сайт не показываем без входа
    if (CFG.url && $("app")) $("app").innerHTML = '<main class="v"><div class="card"><p>' + e(t("offline")) + '</p></div></main>';
    return;
  }
  if (!AUTH) return; // ждём, пока проверится вход
  var r = (location.hash || "#home").slice(1);
  if (!allowed(r)) {
    var to = landing();
    if (to !== r) { location.replace("#" + to); return; }
  }
  unlock();
  baseRender();
};
if (READY) {
  sb = window.supabase.createClient(CFG.url, CFG.key, { auth: { persistSession: true, autoRefreshToken: true } });
  var refresh = function () {
    return loadMe().then(function () {
      var first = !AUTH; AUTH = true;
      if (first || who() !== LAST) { LAST = who(); X.render(); }
    });
  };
  // перерисовываем страницу только если действительно сменился пользователь, его роль или разрешения
  sb.auth.onAuthStateChange(function (ev) { if (ev === "SIGNED_OUT" || ev === "SIGNED_IN") setTimeout(refresh, 0); });
  // когда человек возвращается на вкладку — проверяем, не удалён ли он и не поменялись ли разрешения
  document.addEventListener("visibilitychange", function () { if (document.visibilityState === "visible" && AUTH) refresh(); });
  refresh();
} else X.render();
})();
