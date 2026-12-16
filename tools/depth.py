import json, pathlib

base = pathlib.Path('/tmp/app2/assets')
cards = json.load(open(base / 'cards.json'))
routines = json.load(open(base / 'routines.json'))

have = {c['en'].lower(): c for c in cards['cards']}
n = max(int(c['id'][1:]) for c in cards['cards'])

new = [
 # health
 ('health', 'pill', 'Take medicine', 'يتناول الدواء'),
 ('health', 'hand', 'Blow your nose', 'امخط أنفك'),
 ('health', 'hands', 'Wash hands with soap', 'اغسل يديك بالصابون'),
 ('health', 'bandage', 'Put on a plaster', 'ضع لاصقاً'),
 ('health', 'doctor', 'Take a temperature', 'قس الحرارة'),
 ('health', 'cup', 'Drink water', 'اشرب ماء'),
 ('health', 'bed', 'Rest in bed', 'ارتح في السرير'),
 # family
 ('family', 'family', 'Call grandma', 'اتصل بجدة'),
 ('family', 'food', 'Help with dinner', 'ساعد في العشاء'),
 ('family', 'basket', 'Feed the pet', 'أطعم الحيوان'),
 ('family', 'home', 'Water the plants', 'اسقِ النباتات'),
 ('family', 'food', 'Set the table', 'رتّب السفرة'),
 ('family', 'happy', 'Hug', 'عانق'),
 ('family', 'happy', 'Say sorry', 'اعتذر'),
 # outings
 ('outings', 'clock', 'Wait in line', 'انتظر في الصف'),
 ('outings', 'hand', 'Hold hands', 'أمسك يدي'),
 ('outings', 'door', 'Cross the road', 'اعبر الطريق'),
 ('outings', 'car', 'Get in the car', 'اركب السيارة'),
 ('outings', 'belt', 'Put on a seatbelt', 'اربط الحزام'),
 ('outings', 'map', 'Look at the map', 'انظر الخريطة'),
 # feelings
 ('feelings', 'sleepy', 'I am tired', 'أنا تعبان'),
 ('feelings', 'sad', 'I need help', 'أحتاج مساعدة'),
 ('feelings', 'hungry', 'I am hungry', 'أنا جائع'),
 ('feelings', 'calm', 'Calm down', 'اهدأ'),
 ('feelings', 'calm', 'Take a deep breath', 'خذ نفساً عميقاً'),
 # meals
 ('meals', 'food', 'Try a new food', 'جرّب طعاماً جديداً'),
 ('meals', 'fork', 'Use a fork', 'استخدم الشوكة'),
 ('meals', 'cup', 'Drink from a cup', 'اشرب من الكوب'),
 ('meals', 'food', 'Clear your plate', 'ارفع صحنك'),
 ('meals', 'napkin', 'Wipe your mouth', 'امسح فمك'),
 # tidy
 ('tidy', 'blocks', 'Put toys in the box', 'ضع الألعاب في الصندوق'),
 ('tidy', 'book', 'Put books on the shelf', 'ضع الكتب على الرف'),
 ('tidy', 'basket', 'Put clothes in the basket', 'ضع الملابس في السلة'),
 ('tidy', 'broom', 'Wipe the table', 'امسح الطاولة'),
 ('tidy', 'bin', 'Throw it in the bin', 'ارمِه في السلة'),
 # school
 ('school', 'coat', 'Hang your coat', 'علّق معطفك'),
 ('school', 'book', 'Give the teacher a note', 'أعطِ المعلمة ورقة'),
 ('school', 'shoes', 'Find your shoes', 'ابحث عن حذائك'),
 ('school', 'happy', 'Say hello to the teacher', 'سلّم على المعلمة'),
 ('school', 'family', 'Line up', 'اصطف'),
 # special
 ('special', 'cake', 'Birthday cake', 'كعكة عيد الميلاد'),
 ('special', 'gift', 'Open presents', 'افتح الهدايا'),
 ('special', 'cake', 'Blow out candles', 'اطفئ الشموع'),
 ('special', 'camera', 'Take a photo', 'التقط صورة'),
 ('special', 'family', 'Visit family', 'زُر العائلة'),
 ('special', 'bus', 'Go on a trip', 'اذهب في رحلة'),
]
added = 0
for cat, icon, en, ar in new:
    if en.lower() in have:
        continue
    n += 1
    card = {'id': f'c{n:03d}', 'cat': cat, 'icon': icon, 'en': en, 'ar': ar}
    cards['cards'].append(card)
    have[en.lower()] = card
    added += 1

icons = {c['icon'] for c in cards['cards']}
print('new cards', added, 'total', len(cards['cards']))
print('icons used but unknown?', sorted({i for _, i, _, _ in new} - icons))

def ids(names):
    out = []
    for name in names:
        c = have.get(name.lower())
        if c:
            out.append(c['id'])
    return out

specs = [
 ('toilet', 'wc', 'Toilet, step by step', 'الحمام خطوة بخطوة',
  'The whole trip, in the order it goes.', 'الرحلة كاملة بالترتيب الذي تمشي به.',
  ['Go to the toilet', 'Pull down your trousers', 'Sit on the toilet',
   'Wipe', 'Pull up your trousers', 'Flush', 'Wash hands with soap',
   'Dry your hands']),
 ('handwash', 'hands', 'Washing hands', 'غسل اليدين',
  'Soap, rub, rinse, dry. Twenty seconds.', 'صابون وفرك وشطف وتجفيف، عشرون ثانية.',
  ['Roll up your sleeves', 'Wet your hands', 'Wash hands with soap',
   'Rinse your hands', 'Dry your hands']),
 ('nap', 'sleepy', 'Nap time', 'وقت القيلولة',
  'The middle of the day, wound down slowly.', 'منتصف النهار، بهدوء وتدريج.',
  ['Go to the toilet', 'Take off your shoes', 'Close the curtains',
   'Read a book', 'Lie down', 'Sleep']),
 ('shopping', 'basket', 'Shopping trip', 'رحلة التسوق',
  'From the list at home to the bags at the door.', 'من القائمة في البيت إلى الأكياس عند الباب.',
  ['Write a list', 'Get in the car', 'Put on a seatbelt', 'Hold hands',
   'Put it in the basket', 'Pay', 'Carry the bags']),
 ('guests', 'family', 'When guests come', 'عندما يأتي الضيوف',
  'What happens before, during and after a visit.', 'ما يحدث قبل الزيارة وأثناءها وبعدها.',
  ['Tidy the toys', 'Set the table', 'Wash hands', 'Say hello',
   'Sit at the table', 'Say goodbye']),
 ('travel', 'bus', 'A day of travel', 'يوم سفر',
  'A long trip, broken into things a child can do.', 'رحلة طويلة مقسّمة إلى خطوات يستطيع الطفل فعلها.',
  ['Pack your bag', 'Find your shoes', 'Get in the car', 'Put on a seatbelt',
   'Look at the map', 'Have a snack']),
 ('screentime', 'clock', 'Turning the screen off', 'إطفاء الشاشة',
  'The end of screen time, without a fight.', 'نهاية وقت الشاشة بلا معركة.',
  ['Five more minutes', 'Turn off the screen', 'Put the tablet away',
   'Choose a toy', 'Play']),
 ('sickday', 'doctor', 'A sick day', 'يوم مرض',
  'A quiet day at home when your child is unwell.', 'يوم هادئ في البيت عندما يكون طفلك متعباً.',
  ['Take a temperature', 'Take medicine', 'Drink water', 'Rest in bed',
   'Read a book']),
]
existing_ids = {r['id'] for r in routines['routines']}
made = 0
for rid, icon, en, ar, note_en, note_ar, names in specs:
    if rid in existing_ids:
        continue
    steps = ids(names)
    if len(steps) < 5:
        print('skipped (too few known cards):', rid, len(steps), names)
        continue
    routines['routines'].append({
      'id': rid, 'icon': icon, 'en': en, 'ar': ar,
      'noteEn': note_en, 'noteAr': note_ar, 'steps': steps,
    })
    made += 1

pairs = [('Wash hands with soap', 'Eat breakfast'),
         ('Put on your shoes', 'Go outside'),
         ('Finish homework', 'Play'),
         ('Brush your teeth', 'Story'),
         ('Put toys in the box', 'Screen time'),
         ('Get dressed', 'Breakfast'),
         ('Take medicine', 'Rest in bed')]
have_pairs = {(p['first'], p['then']) for p in routines['firstThen']}
pn = len(routines['firstThen'])
padded = 0
for a, b in pairs:
    ia, ib = ids([a]), ids([b])
    if not ia or not ib:
        print('pair skipped', a, b)
        continue
    if (ia[0], ib[0]) in have_pairs:
        continue
    pn += 1
    routines['firstThen'].append({'id': f'f{pn:02d}', 'first': ia[0], 'then': ib[0]})
    padded += 1

json.dump(cards, open(base / 'cards.json', 'w'), ensure_ascii=False, indent=1)
json.dump(routines, open(base / 'routines.json', 'w'), ensure_ascii=False, indent=1)
print('routines', len(routines['routines']), 'made', made,
      '| firstThen', len(routines['firstThen']), 'added', padded)
