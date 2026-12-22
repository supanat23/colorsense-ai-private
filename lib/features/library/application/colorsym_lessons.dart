/// เนื้อหาโครงสร้างของสัญลักษณ์ ColorSym ที่ใช้ในห้องสมุด
///
/// กฎการผสมมาจากโครงการ ColorSym (แดง = จุด, เหลือง = เส้น, น้ำเงิน = ปลายแหลม
/// และสีผสมรวมสัญลักษณ์ของสีแม่) คู่ของแต่ละสีตรงกับรูปทรงใน `assets/colorsym/`
library;

/// หนังสือในห้องสมุด ชื่อใน enum เป็นส่วนหนึ่งของเส้นทาง `/library/<name>`
enum LibraryBook { intro, basics, mixing, symbols, quiz }

/// สีแม่ 3 สี และขาวกับดำ
const List<String> primarySymCodes = ['R', 'Y', 'B'];
const List<String> neutralSymCodes = ['W', 'K'];

/// สีผสม -> สีที่นำมารวมกัน
const Map<String, List<String>> symMixes = {
  'O': ['R', 'Y'],
  'G': ['Y', 'B'],
  'V': ['R', 'B'],
  'N': ['R', 'Y', 'B'],
  'P': ['R', 'W'],
  'A': ['K', 'W'],
};

/// สีอ้างอิงหลักของแต่ละสัญลักษณ์ (id ใน color_references.json)
const Map<String, String> symReferenceIds = {
  'R': 'red',
  'Y': 'yellow',
  'B': 'blue',
  'W': 'white',
  'K': 'black',
  'O': 'orange',
  'G': 'green',
  'V': 'purple',
  'N': 'brown',
  'P': 'pink',
  'A': 'grey',
};
