# ตั้งค่า BlueStacks ให้ ColorSense AI มีเสียง

BlueStacks ส่วนใหญ่ **ไม่มีโปรแกรมอ่านออกเสียง (TTS engine) และไม่มีเสียงภาษาไทยมาให้** แอปจึงพูดไม่ได้
ทำตามลำดับด้านล่าง แล้วทดสอบที่ ตั้งค่า > เสียง > ทดลองฟัง ในแอป (ถ้ายังไม่มีเสียง แอปจะแสดงสาเหตุให้)

## 1. ตรวจเสียงของ BlueStacks และ Windows

1. เปิดเสียงใน Windows และตรวจว่า Volume Mixer ไม่ได้ปิดเสียง BlueStacks
2. ใน BlueStacks เปิด **การตั้งค่า (ไอคอนเฟือง) > Audio** แล้ว
   - **Output device**: เลือกลำโพง/หูฟังที่ใช้จริง (ถ้าไม่แน่ใจเลือก Default)
   - เลื่อน **Volume** ให้ดัง แล้วกด **Save changes**
3. ในหน้าจอ Android ของ BlueStacks กดปุ่มเพิ่มเสียง (แถบด้านข้าง) ให้ **Media volume** ไม่เป็น 0

## 2. ติดตั้งโปรแกรมอ่านออกเสียงของ Google

1. เปิด **Play Store** ใน BlueStacks (ล็อกอินบัญชี Google)
2. ค้นหาและติดตั้ง **Speech Services by Google** (บาง Store ใช้ชื่อ *Speech Recognition & Synthesis* แพ็กเกจ `com.google.android.tts`)
   ถ้าติดตั้งอยู่แล้วให้กด **อัปเดต**
3. เปิด **System settings** ของ Android ใน BlueStacks (ไอคอน Settings ใน "System apps")
   > **ระบบ > ภาษาและการป้อนข้อมูล > เอาต์พุตการอ่านออกเสียง (Text-to-speech output)**
   เลือก **Speech Services by Google** เป็นโปรแกรมหลัก (Preferred engine)
   (BlueStacks บางรุ่นอยู่ที่ *Languages & input > Advanced > Text-to-speech output*)

## 3. ดาวน์โหลดเสียงภาษาไทย

1. ในหน้า เอาต์พุตการอ่านออกเสียง กดเฟืองข้าง Speech Services by Google
2. เลือก **ติดตั้งข้อมูลเสียง (Install voice data)**
3. เลือก **ไทย (ประเทศไทย)** แล้วกดดาวน์โหลด และถ้าใช้แอปเป็นภาษาอังกฤษให้ดาวน์โหลด **English (United States)** ด้วย
4. กลับหน้าก่อนหน้า กด **Play/ฟังตัวอย่าง** ต้องได้ยินเสียง ถ้าไม่ได้ยินให้กลับไปตรวจข้อ 1

## 4. ไมโครโฟน (สำหรับคำสั่งเสียง กดค้างที่ Orb)

1. BlueStacks **การตั้งค่า > Audio > Input device** เลือกไมโครโฟนของคอมพิวเตอร์ แล้ว Save changes
2. Windows: **Settings > Privacy & security > Microphone** เปิด *Microphone access* และ *Let desktop apps access your microphone*
3. คำสั่งเสียงต้องมีบริการรู้จำเสียงของ Google (แอป **Google** หรือ Speech Services by Google) และมักต้องต่ออินเทอร์เน็ตสำหรับภาษาไทย
4. ครั้งแรกที่กดคำสั่งเสียง ให้กด **อนุญาต** สิทธิ์ไมโครโฟนของ ColorSense AI
   (ถ้าเคยกดปฏิเสธ: Android Settings > Apps > ColorSense AI > Permissions > Microphone > Allow)

## 5. หลังตั้งค่าแล้ว

ปิดแอป ColorSense AI ให้สนิท (ปัดออกจาก Recent apps) แล้วเปิดใหม่ เพื่อให้แอปเชื่อมกับโปรแกรมอ่านออกเสียงตัวใหม่
จากนั้นไปที่ **ตั้งค่า > เสียง > ทดลองฟัง**

| ข้อความที่แอปแสดง | หมายถึง | แก้ที่ |
|---|---|---|
| เครื่องนี้ไม่มีโปรแกรมอ่านออกเสียง | ไม่มี TTS engine | ข้อ 2 |
| เครื่องนี้ยังไม่มีเสียงอ่านภาษาไทย/อังกฤษ | มี engine แต่ไม่มีเสียงภาษานั้น | ข้อ 3 |
| สั่งอ่านแล้วแต่ไม่มีเสียงออก | engine รับคำสั่งแต่ไม่เล่นเสียง | ข้อ 1 และข้อ 5 |
| ไม่มีข้อความแต่ไม่ได้ยิน | แอปพูดแล้ว แต่เสียงไม่ถึงลำโพง | ข้อ 1 (Output device / Volume Mixer) |
