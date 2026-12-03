---
name: lead-engineering-workflow
description: Master engineering workflow and quality protocol for backend systems. Enforces a 7-phase lifecycle (Discover, Plan, Protect, Implement, Verify, Review, Deliver), fix-until-pass diagnostic loop, project-wide task inventory, context-aware security, scoped dual-tier backup, task isolation, staged snapshot verification, and verified historical PromptWork safeguards.
---

# Master Engineering Workflow & Quality Protocol

Skill นี้กำหนดกรอบการทำงานตามมาตรฐานวิศวกรรมของ Lead (Master Engineering Workflow) เพื่อควบคุมคุณภาพ ความปลอดภัย ความถูกต้อง และความน่าเชื่อถือของระบบ Backend ตลอดวงจรชีวิตการพัฒนา (Full Development Lifecycle) ครอบคลุมการสำรวจสถานะจริงของ Repository, การวางแผนและจัดหมวดหมู่ Task ทั้งโปรเจกต์, การสำรองข้อมูลสองระดับที่สามารถกู้คืนได้ตามขอบเขตที่ตรวจสอบแล้ว, การแก้ไขโค้ดแบบแยกขอบเขตงาน, การทดสอบ Staged Snapshot ก่อนทำ Commit, การวิเคราะห์และแก้ไขข้อบกพร่องจนผ่านเกณฑ์ (Fix Until Pass), และการส่งมอบงานที่ตรวจสอบย้อนหลังได้

โครงสร้างเอกสารแบ่งออกเป็น 5 ส่วนหลัก:
1. **Part 1: Foundational Engineering Rules**: กฎวิศวกรรมพื้นฐาน ความปลอดภัย และการจำกัดขอบเขตการอนุมัติ
2. **Part 2: Master Engineering Workflow (The 7-Phase Mandatory Lifecycle)**: วงจรการทำงาน 7 ขั้นตอนหลักสำหรับทุก Task
3. **Part 3: Diagnostic & Remediation Loop (Fix Until Acceptance Criteria Pass)**: วงจรการสืบค้นรากเหง้าปัญหาและแก้ไขจนผ่านการทดสอบ
4. **Part 4: Project-Wide Task Discovery & Backend Domain Inventory**: กรอบการสำรวจ จัดหมวดหมู่ และบันทึก Task ทั้งโปรเจกต์
5. **Part 5: PromptWork Repository Rules (Historical Reference Checklist)**: รายการตรวจสอบและข้อกำหนดเชิงสถาปัตยกรรมเฉพาะของโปรเจกต์ PromptWork (`C:\Itim_Backend`) ซึ่งต้องตรวจสอบกับ Source of Truth ปัจจุบันเสมอ

---

# Part 1: Foundational Engineering Rules (กฎวิศวกรรมพื้นฐาน)

## 1. Dynamic Baseline & Working Tree Discovery (การตรวจสอบสถานะจริง)
1. **ห้ามกำหนด Git Hash เป็น Baseline ถาวร**: ห้ามยึดถือ Commit Hash หรือ Tree Hash ใด ๆ เป็น Baseline ถาวรในคู่มือหรือคำสั่งการทำงาน เนื่องจากประวัติ Git มีการพัฒนาไปข้างหน้าเสมอ
2. **ห้ามเชื่อข้อมูลจากรายงานรอบก่อนหน้า**: ห้ามนำ Commit Hash, รายชื่อไฟล์, สถิติการเปลี่ยนแปลง, ผลการทดสอบ หรือสถานะ Migration จากบันทึกในอดีตมาอ้างอิงว่าเป็นสถานะปัจจุบันโดยไม่ได้ตรวจสอบซ้ำ
3. **ตรวจสอบสดใหม่ทุกครั้งก่อนเริ่มงาน**: ต้องรันคำสั่งสำรวจสถานะจริงของ Repository เสมอ:
   - `git status --porcelain=v1` เพื่อสำรวจสถานะ Working Tree (Modified, Staged, Untracked)
   - `git branch -vv` เพื่อระบุ Branch ปัจจุบันและการเชื่อมโยงกับ Upstream
   - `git log -n 5 --oneline` เพื่อยืนยัน Baseline ล่าสุดที่ได้รับการรับรองจาก Lead หรือทีม
4. **ยืนยัน Upstream Baseline ร่วมกับทีม**: ก่อนเริ่มงานใหม่ ต้องตรวจสอบว่า Branch ทำงานแตกออกมาจาก Baseline ที่ได้รับการอนุมัติอย่างถูกต้อง

## 2. Pre-Execution Side-Effect Check (การตรวจสอบผลข้างเคียงก่อนรันคำสั่ง)
1. **วิเคราะห์พฤติกรรมคำสั่งก่อนสั่งรัน**: ก่อนรันคำสั่งทดสอบ, Script ใน `package.json`, หรือคำสั่งที่เข้าใจว่าเป็น Read-Only ต้องตรวจสอบเนื้อหาภายใน Script นั้นก่อนเสมอ
2. **จุดตรวจสอบผลข้างเคียง (Side Effects)**:
   - มีการเขียน ทับ หรือลบไฟล์ใน Workspace หรือไม่
   - มีการแก้ Schema, รัน Reset, Truncate, หรือ Migrate ข้อมูลใน Database หรือไม่
   - มีการส่ง Request, ส่ง Telemetry, หรือเรียกใช้งาน External Network Services หรือไม่
3. **ป้องกันคำสั่งทำลายล้าง**: ห้ามรันคำสั่งที่มีความเสี่ยงสูง เช่น `git reset --hard`, `git clean -fd`, `docker compose down -v`, หรือคำสั่งลบโฟลเดอร์แบบ Recursive โดยไม่ได้รับการยืนยันอย่างชัดเจน

## 3. Evidence-Based Claims & Anti-Hallucination Gate (การอ้างอิงหลักฐานจริง)
1. **ห้ามสรุปผลโดยปราศจากหลักฐานเชิงประจักษ์**: ห้ามกล่าวอ้างว่า Test ผ่าน, Build ผ่าน, Backup สำเร็จ, หรือ Deploy พร้อมทำงาน โดยไม่มี Log, Exit Code หรือผลลัพธ์จากการดำเนินการจริงมายืนยัน
2. **เกณฑ์หลักฐานขั้นต่ำ**:
   - การรัน Test: ต้องแสดงจำนวนชุดทดสอบ, จำนวน Pass/Fail, และเวลาที่ใช้
   - การ Typecheck/Build: ต้องแสดงผลลัพธ์ Exit Code 0 และข้อความยืนยันการคอมไพล์สำเร็จ
   - การ Backup: ต้องแสดง Manifest จำนวนไฟล์, Checksum และบันทึกผลการยืนยันความสมบูรณ์
3. **การทดสอบจริง vs การจำลอง**: หากเป็นการทดสอบในระบบจำลอง (In-Memory/Mock) ต้องระบุอย่างชัดเจนว่าเป็นการจำลอง และห้ามนำไปอ้างว่าเป็นการทดสอบระดับ Integration กับ Database หรือ Cache จริง

## 4. Context-Aware Security Principles (หลักความปลอดภัยตามบริบทระบบ)
การบังคับใช้มาตรการความปลอดภัยต้องพิจารณาตาม Threat Model และสถาปัตยกรรมของระบบ โดยหลีกเลี่ยงการบังคับใช้กฎแบบเหมารวม:
1. **Identity & Authority Verification**: สำหรับระบบที่มีการยืนยันตัวตน ห้ามเชื่อถือ Identity (เช่น User ID, Role, Email) ที่ส่งมาใน Request Body หรือ Header โดยตรง ต้องตรวจสอบความถูกต้องผ่าน Cryptographic Signature (เช่น JWT) หรือ External Identity Provider เสมอ
2. **Parameter Hygiene**: Request Parameters และฟิลด์ใน DTO ต้องได้รับการ Validate และใช้งานจริงใน Logic ทางธุรกิจ หากมีฟิลด์ที่เลิกใช้แล้วต้องทำเครื่องหมาย `@deprecated` อย่างชัดเจน
3. **Contextual Cryptographic Comparison**:
   - ใน Endpoint หรือฟังก์ชันที่มีการตรวจสอบ Secret, API Key, หรือ Signature Hash ต้องใช้ Timing-Safe Comparison Function เพื่อป้องกัน Side-Channel Timing Attacks
   - สำหรับการเปรียบเทียบข้อความทั่วไปที่ไม่ใช่ข้อมูลความลับหรืออยู่นอก Attack Surface ไม่จำเป็นต้องบังคับใช้ Timing-Safe เพื่อไม่สร้างความซับซ้อนเกินความจำเป็น
4. **Fail-Fast vs Resilient Degradation**:
   - หากขาดคอนฟิกความปลอดภัยระดับวิกฤต (เช่น Signing Key หายไป หรือมีการเปิดโหมด Bypass ใน Production) ระบบต้องหยุดการทำงานทันที (Fail-Fast on Boot) เพื่อไม่ให้เปิดช่องโหว่
   - สำหรับ Service ภายนอกที่ไม่กระทบความปลอดภัยของระบบหลัก ให้พิจารณาใช้ Graceful Degradation หรือ Circuit Breaker ตามความเหมาะสมของสถาปัตยกรรม
5. **Zero Insecure Secrets Exposure**: ห้าม Commit หรือบันทึก Secret, Password, Private Key, หรือเนื้อหาไฟล์ `.env` ลงใน Git History, Log Output, หรือรายงานสรุป

## 5. Dual-Tier Backup & Scoped Recoverability Protocol (การสำรองข้อมูลที่กู้คืนได้ตามขอบเขต)
การสำรองข้อมูลต้องสอดคล้องกับระดับความเสี่ยง โดยหลีกเลี่ยงการรับประกันลอยๆ ว่าสามารถกู้คืนได้ "100%" แต่ให้ใช้หลักการ **"กู้คืนได้ครบถ้วนตามขอบเขตที่ระบุและตรวจสอบแล้ว (Scoped & Verified Recoverability)"**:

### 5.1 เกณฑ์การประเมินความเสี่ยงและการตัดสินใจ
- **ความเสี่ยงต่ำ (Low Risk)**: การอ่านโค้ด, การตรวจสอบ Git Status, การรัน Unit Test แบบ Isolated -> *ไม่ต้องทำ Backup*
- **ความเสี่ยงปานกลาง (Medium Risk)**: การแก้ไขโค้ดเฉพาะจุดภายใน Task เดียวกัน -> *บันทึกสถานะ Git Diff ของไฟล์ที่แก้*
- **ความเสี่ยงสูง (High Risk)**: การสลับ Branch (`git checkout`/`git switch`), การย้าย Uncommitted Work, การจัดเตรียม Staging, การรัน Script โครงสร้างโปรเจกต์ หรือการทำความสะอาด Workspace -> *ต้องทำ Dual-Tier Backup เต็มรูปแบบก่อนเริ่มดำเนินการ*

### 5.2 โครงสร้างการสำรองข้อมูลสองระดับ (Dual-Tier Backup Structure)
เมื่อประเมินว่าเป็นงานความเสี่ยงสูง ต้องดำเนินการสำรองข้อมูลให้ครบทั้ง 2 ส่วน:
1. **Tier 1: Sanitized Manifest Backup (สำหรับการตรวจสอบและแชร์อย่างปลอดภัย)**:
   - คำสั่ง `git diff HEAD` ครอบคลุมเฉพาะไฟล์ Tracked ที่มีการแก้ไขเท่านั้น **ไม่ครอบคลุม Untracked Files (`??`) และไฟล์ Binary** จึงไม่ถือว่า `git diff` เป็น Backup ที่สมบูรณ์ในตัวเอง
   - สร้าง Manifest บันทึกรายการไฟล์ทั้งหมดใน Working Tree แยกตามสถานะ (Tracked Modified, Staged, Untracked, Binary) พร้อมระบุ File Path, File Size และ Checksum (SHA-256)
   - ส่งออก Patch สำหรับ Tracked Text Files: `git diff HEAD > patch_tracked.diff`
   - คัดลอก Untracked Files ทั่วไป (ยกเว้นไฟล์ที่มี Secrets) ไปยังโฟลเดอร์สำรอง
   - สำหรับไฟล์คอนฟิกที่มี Secrets (เช่น `.env`, `.env.local`): สร้างสำเนา Sanitized/Redacted โดยคงชื่อ Key, โครงสร้างตัวแปร และ Non-sensitive Settings ไว้ แต่ทำการ Mask ค่า Secrets จริง เพื่อให้บันทึกไว้ใน Manifest ได้โดยไม่รั่วไหล
   - **ข้อห้ามเด็ดขาด**: ห้ามนำค่า Secret จริงใส่ลงใน Manifest, Log, หรือรายงานสรุป
2. **Tier 2: Recoverable Backup via Authorized Secure Storage (การเก็บรักษาต้นฉบับเพื่อกู้คืนได้ตามขอบเขต)**:
   - เพื่อให้สามารถกู้คืนสภาพแวดล้อมกลับมาทำงานได้ตามขอบเขตงานเดิม ต้องมีสำเนาต้นฉบับของไฟล์ Untracked ทั้งหมด, ไฟล์ Binary, ไฟล์ที่แก้ไขเฉพาะใน Working Tree และไฟล์คอนฟิกที่มีข้อมูลจำเป็นต่อการทำงาน
   - **หลักเกณฑ์การตรวจสอบ Secure Storage ตามหลักฐานจริง**:
     - พื้นที่สำรองต้องได้รับการอนุญาตอย่างชัดเจนและมีหลักฐานการจำกัดสิทธิ์เข้าถึงจริง (Verified Access Restrictions)
     - ต้องตรวจสอบสิทธิ์การเข้าถึง (Access Control Lists - ACL), การเข้ารหัสข้อมูลขณะพัก (Encryption-at-Rest) หรือมาตรการป้องกันความปลอดภัยที่เหมาะสมตามสภาพแวดล้อมจริง เมื่อสามารถตรวจสอบได้
     - **ข้อห้ามการทึกทักความปลอดภัย (Anti-Presumption Rule)**: ห้ามถือว่าชื่อ Directory (เช่น โฟลเดอร์ชื่อ `.secure` หรือ `backup`), Hidden Folder หรือตำแหน่งที่อยู่ภายใต้ Home Directory (`%USERPROFILE%` หรือ `~`) เป็นพื้นที่ปลอดภัยโดยอัตโนมัติ และห้ามกำหนดพาธใด (รวมถึง `%USERPROFILE%\.antigravity\secure_backups\`) เป็น Secure Location โดยปราศจากหลักฐานยืนยันสิทธิ์ ACL และการป้องกันข้อมูล
     - **การจัดการกรณีไม่มี Secure Storage ที่ยืนยันได้**:
       - ห้ามสร้างหรือคัดลอกไฟล์ที่มี Secrets ไปยังพื้นที่ที่ยังไม่ผ่านการตรวจสอบความปลอดภัยเด็ดขาด
       - ห้ามสร้างโฟลเดอร์สำหรับเก็บ Secrets ขึ้นเองโดยพลการ
       - ห้ามลบ ทำลาย หรือเขียนทับไฟล์ต้นฉบับเพื่อแก้ปัญหาการสำรองข้อมูล
       - ให้รายงานข้อจำกัดต่อ Lead พร้อมเสนอทางเลือกการจัดเก็บที่ปลอดภัย และ **หยุดเฉพาะขั้นตอนการกระทำที่ต้องพึ่งพาการสำรองข้อมูลที่มี Secrets** ส่วนงานวิเคราะห์แบบ Read-only, การตรวจสอบระบบ หรืองานแก้ไขที่ไม่มีความเสี่ยงด้าน Secrets ยังคงดำเนินการต่อได้ตามขอบเขตที่ได้รับมอบหมาย
   - **ห้ามละทิ้งไฟล์ที่มี Secrets โดยไม่ตรวจสอบ**: ห้ามข้ามหรือทิ้งไฟล์ที่มี Secrets โดยเด็ดขาด เพราะไฟล์เหล่านั้นมักมีการเพิ่มตัวแปรใหม่ ค่าพอร์ตทดสอบ หรือการตั้งค่าที่จำเป็นต่อการกู้คืนระบบ
3. **บันทึกข้อยกเว้นและสิ่งที่สำรองไม่ได้ (Exclusions & Unbacked Prerequisites Log)**:
   - ในรายงาน Backup ต้องระบุอย่างชัดเจนว่ามี:
     1. ไฟล์ที่ไม่สามารถสำรองได้เนื่องจากข้อจำกัดด้าน Permission หรือความปลอดภัย
     2. ข้อยกเว้น (Exclusions) เช่น แคชที่ถูกละเว้น (`node_modules`, `.next`, `.turbo`)
     3. ข้อมูลที่จำเป็นต่อการกู้คืนระบบแต่ไม่ได้รวมอยู่ใน Backup (เช่น External Credentials ใน Cloud Secret Manager, ตัวแปรระดับ OS, หรือสภาพแวดล้อมเครือข่าย)
   - **ห้ามเปิดเผย Secrets ในบันทึกนี้เด็ดขาด** ให้ระบุเฉพาะชื่อตัวแปรหรือคีย์ที่ต้องการ
4. **การตรวจสอบความครบถ้วนและการทดสอบกู้คืน (Verification & Dry-Run)**:
   - ตรวจสอบความครบถ้วนของ Backup เทียบกับ Manifest: ยืนยันจำนวนไฟล์, ขนาดไฟล์ และ Checksum ระหว่างต้นฉบับกับสำเนา
   - ทดสอบการกู้คืนในพื้นที่แยก (Dry-Run Restore): จำลองการ Extract สำเนาลงในโฟลเดอร์ชั่วคราวเพื่อตรวจสอบว่าไฟล์ครบและโครงสร้าง Directory ถูกต้องตามขอบเขตที่ระบุ
   - **กฎเหล็กการหยุดอย่างปลอดภัย (Halt Invariant)**:
     - หากไม่สามารถรักษาข้อมูลที่จำเป็นต่อการกู้คืนระบบ (รวมถึง Secrets ใน Secure Storage) ไว้อย่างปลอดภัยและตรวจสอบได้ **ต้องสั่งหยุดการทำงานทันที (HALT)** ห้ามดำเนินขั้นตอนที่เสี่ยงต่อการสูญหายของ Working Tree จนกว่าจะมีวิธีจัดเก็บที่ปลอดภัย
     - **ห้ามอ้างว่า Backup สำเร็จ** จนกว่าจะมีผลตรวจสอบ Manifest และ Checksum ยืนยันความครบถ้วน

## 6. Task Isolation & Staged Snapshot Verification (การแยกงานและการตรวจ Staged Snapshot)
1. **One Task = One Commit**: งานแต่ละ Task ต้องถูกแยกออกจากกันอย่างเด็ดขาด ทั้งในระดับการพัฒนาและประวัติ Git
2. **ห้ามใช้คำสั่งเหมาเข่ง**: ห้ามใช้ `git add .`, `git add -A`, หรือ `git commit -a` โดยเด็ดขาด
3. **Selective Hunk Staging (`git add -p`)**: เมื่อแก้ไขไฟล์ที่ใช้ร่วมกัน ให้ Stage เฉพาะ Hunk ที่เป็นของ Task ตนเอง
4. **Staged Snapshot Verification Protocol (การทดสอบสิ่งที่จะ Commit จริง)**:
   - **ข้อจำกัดจริงของ Git**:
     - การรัน Build หรือ Test บน Working Tree ปกติ **ไม่ได้พิสูจน์ว่า Staged Snapshot สมบูรณ์** เพราะ Compiler และ Test Runner ยังคงอ่านไฟล์ Unstaged และ Uncommitted Changes อื่นที่ค้างอยู่ใน Working Tree ซึ่งอาจนำไปสู่ผลการทดสอบผ่านลวง (False Positive)
     - คำสั่ง `git worktree add` ทั่วไป **ไม่ได้คัดลอก Staged Changes จาก Index เดิมมาด้วยโดยอัตโนมัติ**
     - คำสั่ง `git checkout-index --prefix=<temp-dir>/ -a` ส่งออกไฟล์จาก Index ได้ แต่ไม่ได้รับประกันว่าจะได้โปรเจกต์ที่พร้อม Build ทันที (อาจขาด `node_modules`, ไฟล์ที่ถูก `.gitignore`, หรือ Configuration ที่จำเป็น) และไม่รวม Untracked Files โดยอัตโนมัติ
   - **การส่งออก Staged Patch ที่ครอบคลุม Binary และการเปลี่ยนแปลงทุกประเภท**:
     - การสร้าง Patch จาก Staging Index ต้องใช้คำสั่ง:
       `git diff --cached --binary > staged.patch`
       เพื่อรองรับการเปลี่ยนแปลงทุกรูปแบบ ทั้ง Add, Modify, Delete, และ Binary Files
   - **Workflow การตรวจสอบ Staged Snapshot ในพื้นที่แยก**:
     1. **รักษา Working Tree และ Index เดิมไว้**: ห้ามรันคำสั่ง `git stash`, `git checkout -f`, หรือ `git reset` บน Working Tree เดิมเพื่อสร้างสภาพแวดล้อมทดสอบเด็ดขาด
     2. **สร้างพื้นที่ทดสอบชั่วคราวบน Base Commit ที่ตรงกัน**: นำ `staged.patch` ไปทดสอบบน Worktree หรือไดเรกทอรีชั่วคราวที่แตกมาจาก **Base Commit เดียวกันกับที่สร้าง Index**
     3. **ตรวจสอบความสมบูรณ์ก่อน Apply**: รัน `git apply --check staged.patch` ในพื้นที่ทดสอบ เพื่อยืนยันว่า Patch สามารถ Apply ได้อย่างสมบูรณ์ ปราศจาก Conflict และไม่มีไฟล์ที่ถูกละไว้โดยไม่ตั้งใจ
     4. **จัดเตรียมสภาพแวดล้อมที่จำเป็น**: จัดเตรียม Dependencies (`node_modules`), รันคำสั่งสร้าง Generated Files (เช่น `prisma generate`), และวาง Configuration พื้นฐานที่จำเป็นในพื้นที่แยกนั้น
     5. **การแยกแยะผลลัพธ์อย่างเคร่งครัด**:
        - **แยกให้ชัดเจนระหว่าง "Build/Test ผ่าน" กับ "ยืนยันแล้วว่าเป็น Staged Snapshot ที่จะ Commit จริง"**: การที่โค้ดคอมไพล์ผ่านไม่ได้หมายความว่าพื้นที่ทดสอบนั้นตรงกับสิ่งที่จะ Commit จนกว่าจะพิสูจน์ได้ว่าไม่มีไฟล์แปลกปลอมจากภายนอกรั่วไหลเข้ามาช่วย
     6. **ข้อห้ามและการหยุดอย่างปลอดภัย (Halt on Unprovable Parity)**:
        - หากไม่สามารถพิสูจน์ความตรงกันของ Snapshot กับสิ่งที่จะ Commit จริงได้ **ต้องรายงานข้อจำกัดต่อ Lead และหยุดการทำงานทันที (HALT)** ห้ามสรุปหรืออ้างว่า Staged Snapshot ผ่านการทดสอบแล้วเป็นอันขาด

## 7. Approval Scope Bounding & Strict Stop Conditions (การจำกัดขอบเขตการอนุมัติและจุดหยุดรอ)
1. **Approval Scope Invariant**: การอนุมัติมีขอบเขตจำกัดตามบริบทที่ระบุ การได้รับความเห็นชอบในขั้นตอนหนึ่ง ไม่ถือว่าได้รับความเห็นชอบในขั้นตอนถัดไป:
   `Inspect != Edit != Stage != Commit != Push/Merge/Deploy`
   - *Inspect / Analyze* != *Edit*: การอนุญาตให้ตรวจ/วิเคราะห์ ไม่เท่ากับอนุญาตให้แก้โค้ด
   - *Edit* != *Stage*: การอนุญาตให้แก้โค้ด ไม่เท่ากับอนุญาตให้ `git add`
   - *Stage* != *Commit*: การอนุญาตให้ Stage ไม่เท่ากับอนุญาตให้ `git commit`
   - *Commit* != *Push / Merge / Deploy*: การอนุญาตให้ Commit ในเครื่อง ไม่เท่ากับอนุญาตให้ส่งขึ้น Remote หรือ Deploy
2. **การแยกขอบเขต Task**: การได้รับอนุมัติให้ทำงานใน Task หนึ่ง ไม่ถือว่าได้รับอนุมัติให้แตะต้องไฟล์ของ Task อื่น แม้จะอยู่ในไฟล์เดียวกัน
3. **Strict Stop Conditions (เงื่อนไขที่ต้องสั่งหยุดการทำงานทันที)**:
   - ต้องแก้ไขไฟล์ที่เป็นของ Lead (เช่น PLT-01 Core State Machine) โดยไม่มีการมอบหมายหรืออนุมัติชัดเจน
   - มีข้อกำหนด (Requirements) หรือพฤติกรรมทางธุรกิจที่ขัดแย้งกันอย่างมีนัยสำคัญ
   - ต้องดำเนินการ Destructive Database Migration (เช่น ลบคอลัมน์, Drop Table, Truncate)
   - ต้องใช้ Credentials ใหม่ หรือปรับเปลี่ยน Environment Configuration โดยไม่มีสิทธิ์
   - ต้องลบหรือละทิ้ง Pending Changes / Uncommitted Work ของผู้ใช้อื่น
   - ต้อง Deploy หรือเปลี่ยนแปลง Shared/Staging/Production Environment
   - ไม่สามารถพิสูจน์ความปลอดภัยของการแก้ไขหรือผลกระทบที่อาจเกิดขึ้นได้
   - Test Failure เกิดจาก Dependency หรือ External Environment ที่ไม่สามารถควบคุมได้อย่างปลอดภัย
4. **Safe Actions ระหว่างรอการอนุมัติ**: ระหว่างรอการตัดสินใจจาก Lead ให้อนุญาตเฉพาะ:
   - ดำเนินการวิเคราะห์แบบ Read-only
   - รวบรวมหลักฐานและข้อมูล Logs
   - ร่างทางเลือกในการแก้ปัญหาเชิงสถาปัตยกรรม (Design Alternatives)
   - จัดเตรียม Test Plan และ Verification Checklist ล่วงหน้า

---

# Part 2: Master Engineering Workflow — Mandatory Lifecycle (วงจร 7 ขั้นตอนหลัก)

ทุกงานวิศวกรรมที่ดำเนินการบนระบบ Backend ต้องดำเนินตามวงจร 7 ขั้นตอนหลักอย่างเคร่งครัด:

```mermaid
flowchart LR
    P1[Phase 1: Discover] --> P2[Phase 2: Plan]
    P2 --> P3[Phase 3: Protect]
    P3 --> P4[Phase 4: Implement]
    P4 --> P5[Phase 5: Verify]
    P5 --> P6[Phase 6: Review]
    P6 --> P7[Phase 7: Deliver]
```

## Phase 1: Discover (สำรวจสถานะจริง)
- **Git Context Discovery**: ตรวจสอบ Repository root, Current branch, HEAD commit, Commit history ล่าสุด 5 รายการ (`git log -n 5 --oneline`), และสถานะ Working tree (`git status --porcelain=v1`)
- **Working Tree Classification**: จำแนกรายการเปลี่ยนแปลงให้ชัดเจน: Tracked Modified, Staged, Untracked, Deleted
- **Source of Truth Check**: ตรวจสอบเอกสารความต้องการจริง, Task Backlog, Handoff notes, Decision logs, และ Acceptance criteria ปัจจุบัน
- **Environment & Build Reality**: ตรวจสอบสถานะจริงของ Tests, CI pipeline status, Package dependencies, Prisma schema, และ Migration history จากไฟล์จริงใน Workspace
- **Evidence Separation**: แยกแยะข้อเท็จจริงที่ตรวจสอบได้ (Confirmed Facts), ข้ออนุมาน (Design Inferences), และข้อสมมติที่ยังไม่ยืนยัน (Unverified Assumptions)
- **Anti-Assumption Rule**: ห้ามสรุปว่า Task เสร็จสิ้นหรือมีสถานะ PASS เพียงเพราะมีไฟล์อยู่ หรือมีข้อความในรายงานรอบก่อนหน้า

## Phase 2: Plan (วางแผนขอบเขตและเกณฑ์การยอมรับ)
- **Task Identity**: ระบุ Task ID, Objective, Task Owner, Scoped Files, และ Acceptance Criteria ที่ชัดเจน
- **Dependencies & Pre-requisites**: ตรวจสอบลำดับการทำงานและงานที่ต้องพึ่งพา (Dependencies)
- **Role Boundary Separation**: แยกแยะขอบเขตชัดเจนระหว่าง:
  - งานที่ Dev/Agent ได้รับอนุญาตให้แก้ไข
  - งานที่เป็นสิทธิ์ขาดของ Lead (เช่น PLT-01)
  - งานที่ต้องรอการตัดสินใจจาก Product Owner / Architect
- **Risk Assessment & Test Plan**: ระบุไฟล์ที่จำเป็นต้องแก้, ไฟล์ที่ห้ามแตะต้อง (Forbidden Files), ความเสี่ยงที่อาจเกิดขึ้น, และแผนการทดสอบครอบคลุมทั้ง Unit, Integration และ Regression
- **Objective Selection & Authorization Boundaries**:
  - Agent สามารถค้นหา วิเคราะห์ จัดลำดับความสำคัญ และเสนอแนะ Task ถัดไปจาก Task Inventory ตามสถานะจริงของ Repository ได้
  - **Task Selection != Task Authorization**: การเลือกหรือจัดลำดับ Task ไม่เท่ากับการได้รับอนุมัติให้ลงมือทำ Agent จะลงมือ Implement ได้เฉพาะ Task ที่ผู้ใช้หรือ Lead มอบหมายไว้แล้ว หรือได้รับการอนุมัติอย่างชัดเจนเท่านั้น
  - **No Autonomous Task Hopping**: การทำ Task ก่อนหน้าเสร็จสิ้น ไม่ถือเป็นการอนุมัติให้เริ่ม Task ถัดไปโดยอัตโนมัติ และการอนุญาตให้ตรวจวิเคราะห์ Repository (Inspect) ไม่เท่ากับการอนุญาตให้แก้ไขโค้ด (Edit)
  - **Batch Task Execution**: หากผู้ใช้หรือ Lead มีการมอบหมายงานแบบหลาย Task (Batch Assignment) ไว้อย่างชัดเจนและระบุลำดับขอบเขตไว้ล่วงหน้าแล้ว ให้ดำเนินการต่อเนื่องตามลำดับและขอบเขตที่ได้รับอนุมัตินั้นได้โดยไม่ต้องหยุดถามซ้ำทุก Task
- **Escalation Trigger**: หากความเป็นเจ้าของงาน (Ownership) ขอบเขต หรือข้อกำหนดไม่ชัดเจน ให้หยุดและเตรียมคำถามเพื่อขอความชัดเจนจากผู้มีอำนาจ ห้ามตัดสินใจทึกทักแทน Lead

## Phase 3: Protect (ปกป้องงานเดิมและเตรียมสำรองข้อมูล)
- **Pending Work Protection**: ตรวจสอบและปกป้องงานเดิมของผู้ใช้ที่ค้างอยู่ใน Working Tree
- **Risk-Based Backup Execution**: ดำเนินการสำรองข้อมูลตามเกณฑ์ใน Part 1 Section 5:
  - สำหรับงานความเสี่ยงสูง ให้ทำ Dual-Tier Backup เต็มรูปแบบ
  - Tier 1: บันทึก Sanitized Manifest, Checksums, Tracked Patches, และ Safe Untracked Files
  - Tier 2: เก็บต้นฉบับและ Sensitive Files เฉพาะใน Authorized Secure Storage ที่ได้รับอนุญาต
- **Backup Verification & Dry-run**: ตรวจสอบความถูกต้องของ Checksum และทดสอบ Dry-run Restore ในโฟลเดอร์ชั่วคราว
- **No Insecure Secret Copy**: ห้ามคัดลอก Secrets ลงใน Backup ที่ไม่ปลอดภัย
- **Anti-Destructive Clean**: ห้ามรันคำสั่ง `git reset --hard` หรือ `git clean -fd` เพื่อทำให้ Working Tree สะอาดโดยเด็ดขาด
- **Halt on Insecure State**: หากไม่สามารถปกป้องงานที่มีอยู่ได้อย่างปลอดภัยและกู้คืนได้ ให้สั่งหยุดการทำงานเฉพาะส่วนที่มีความเสี่ยงทันทีและรายงาน Blocker

## Phase 4: Implement (แก้ไขโค้ดเฉพาะจุดที่ได้รับอนุญาต)
- **Strict Scope Bounding**: แก้ไขเฉพาะ Task และไฟล์ที่ได้รับมอบหมายเท่านั้น
- **Pre-edit Contract Check**: ตรวจสอบ Source code, Callers, DTO/Contracts, Database Schema, และ Existing Tests ก่อนลงมือแก้ไข
- **Small & Verifiable Changes**: ทำการเปลี่ยนแปลงขนาดเล็ก มีความต่อเนื่องทางตรรกะ และสามารถตรวจสอบย้อนหลังได้
- **Governance Invariants**:
  - ห้ามแก้ไขงานของ Lead หรือ Shared Integration Files (`main.ts`, `app.module.ts`, `schema.prisma`) โดยไม่มีความเห็นชอบชัดเจน
  - ห้ามแก้ไข Migration ที่ถูก Apply ไปแล้วใน `prisma/migrations/`
  - ห้ามทำ Destructive Database Schema Changes (เช่น Drop Table, Drop Column) โดยไม่ได้รับอนุมัติ
  - ห้ามสร้าง Entity Status, Domain Event, API Contract, หรือ Business Rule ขึ้นมาจากการคาดเดา
- **Test-Driven Rigor**: เพิ่ม Regression Tests เพื่อครอบคลุมการเปลี่ยนแปลง และ **ห้ามแก้ไขหรือลดทอนความเข้มงวดของ Existing Tests เพื่อทำให้ผลเป็น PASS โดยเด็ดขาด**

## Phase 5: Verify (การตรวจสอบอย่างรอบด้าน)
ตรวจสอบคุณภาพระบบอย่างเป็นระบบตามขอบเขตของ Task และระดับคำสั่งที่ได้รับอนุญาต:
1. **Formatting & Static Analysis**: ตรวจสอบ Linter และ Formatter
2. **TypeScript Compilation**: ตรวจสอบ Typecheck (`tsc --noEmit` หรือ build script)
3. **Unit Tests (Isolated & Mocked)**: รันชุดทดสอบระดับ Unit สำหรับโมดูลที่แก้ไข ที่ทำงานบน In-Memory หรือจำลอง Dependencies ด้วย Mocks/Stubs
4. **Integration Tests (Real Isolated Dependencies)**: รันชุดทดสอบ Integration ที่เชื่อมต่อกับ Isolated Real Database, Real Cache (เช่น Redis Instance จริง) หรือ Containerized Services จริงเท่านั้น
   - **Anti-Conflation Rule**: ห้ามเรียก Mocked หรือ In-Memory Test ว่าเป็นการทดสอบ Integration กับ Database/Cache จริงเด็ดขาด ต้องระบุประเภท Test Environment และ Dependencies ที่ใช้งานจริงในรายงานผลเสมอ
   - หากไม่มี Database/Cache จริงที่แยกไว้สำหรับการทดสอบ หรือไม่ได้รันการทดสอบกับบริการจริง ให้บันทึกสถานะเป็น `NOT VERIFIED` หรือสถานะที่ตรงกับหลักฐานเชิงประจักษ์
   - ห้ามติดตั้ง Service, ห้ามเปิด Container ใหม่ หรือเปลี่ยนแปลง Shared Database Environment โดยไม่ได้ตรวจสอบผลกระทบและไม่ได้รับอนุมัติจาก Lead ล่วงหน้า
5. **API & End-to-End Tests (Full Application Flow)**: ตรวจสอบ Request/Response Contract, HTTP Status Codes, Middleware, Filters, Guards และ Data Flow ผ่าน Application Runtime จริงตามขอบเขตที่ทดสอบ
6. **Prisma Integrity**: ตรวจสอบ `prisma validate` และ `prisma generate`
7. **Migration Consistency**: ตรวจสอบว่า Migration Script ใหม่สอดคล้องกับ `schema.prisma`
8. **Application Build**: ตรวจสอบว่า API Service และ Background Workers คอมไพล์สำเร็จ (Exit Code 0)
9. **Security & Authorization**: ตรวจสอบ Guard, Token Verification, RBAC และ Validation Pipe
10. **Concurrency & Resilience**: ตรวจสอบ Race Condition, Idempotency, Retry, และ Event Handling
11. **Regression Boundary**: ตรวจสอบโมดูลข้างเคียงที่อาจได้รับผลกระทบ
12. **Staged Snapshot Verification**: เมื่อเตรียม Commit ให้ตรวจสอบผ่าน Staged Patch ตาม Protocol ใน Part 1 Section 6
- **Safety Restriction**: ห้ามรันคำสั่งที่แก้ไขฐานข้อมูลจริง หรือส่งผลต่อสภาพแวดล้อมระบบภายนอกโดยไม่ได้รับอนุญาตก่อน
- **Standardized Status Classification**: ระบุผลการทดสอบด้วยสถานะมาตรฐานเท่านั้น: `PASS`, `PARTIAL`, `BLOCKED`, `FAIL`, หรือ `NOT VERIFIED` พร้อมแนบหลักฐานจริง

## Phase 6: Review (การตรวจทานความถูกต้องและความปลอดภัย)
การตรวจทานโค้ดต้องครอบคลุมมิติต่าง ๆ โดยละเอียด แม้ว่า Tests หรือ Build จะผ่านแล้ว:
- **Correctness & Domain Logic**: สอดคล้องกับ Business Requirements และ Edge Cases
- **Security & Authorization**: ตรวจสอบ BOLA, Input Sanitization, Cryptographic Verification, และ Least Privilege
- **Error Handling**: ตรวจสอบ Exception Filter, Standardized Error DTO, และไม่มี Raw DB Error รั่วไหล
- **Concurrency & Locking**: ตรวจสอบ Optimistic Versioning, Database Transaction Isolation, และ Race Freedom
- **Idempotency Semantics**: ตรวจสอบการไม่ Re-execute Business Logic ซ้ำ, Safe Retries, และ Recovery Path
- **Event & Messaging Delivery**: ตรวจสอบ Transactional Outbox, At-least-once Delivery, และ Consumer Deduplication
- **Data Integrity**: ตรวจสอบ Foreign Keys, Cascades, และ Nullability ใน Schema
- **Secrets & Logging Hygiene**: ตรวจสอบว่าไม่มี Token, Password, หรือ Sensitive Data ปรากฏใน Logger
- **Diff & Staged Parity**: ตรวจสอบ `git diff` ว่าตรงกับสิ่งที่ทดสอบ และไม่มีการแก้ไขไฟล์นอกเหนือขอบเขต Task

## Phase 7: Deliver (การสรุปส่งมอบงานที่ตรวจสอบย้อนหลังได้)
สรุปผลการดำเนินงานอย่างมืออาชีพและตรงไปตรงมา โดยระบุข้อมูลครบถ้วน:
- **Task Identity & Motivation**: Task ID ที่ดำเนินการ และเหตุผลในการเลือก
- **Files Changed**: รายการไฟล์ที่แก้ไข พร้อมเหตุผลประกอบรายไฟล์
- **Root Cause & Behavior Change**: รากเหง้าของปัญหาและพฤติกรรมของระบบที่เปลี่ยนแปลงไป
- **Test Evidence**: รายการชุดทดสอบที่รันจริง ผลลัพธ์ (Pass/Fail count), และเวลาที่ใช้
- **Unverified Scope**: รายการการทดสอบที่ไม่ได้รัน พร้อมระบุเหตุผลและข้อจำกัดทางเทคนิค
- **Acceptance Criteria Audit**: รายการเกณฑ์การยอมรับที่ผ่านและยังไม่ผ่าน
- **Known Risks & Technical Debt**: ความเสี่ยงที่รับรู้และงานที่ต้องติดตามต่อ (Follow-up Tasks)
- **Repository State**: สถานะ Git Working Tree หลังเสร็จสิ้นการดำเนินงาน
- **Blockers & Lead Approvals Needed**: ประเด็นที่ติดขัดและการตัดสินใจที่ต้องการจาก Lead
- **Commit/PR Readiness**: การประเมินความพร้อมในการ Commit หรือเปิด Pull Request
- **Strict Prohibition**: **ห้าม Commit, Push, Merge, หรือ Deploy โดยอัตโนมัติ** ต้องได้รับการอนุมัติอย่างชัดเจนสำหรับการกระทำนั้น ๆ เสมอ

---

# Part 3: Diagnostic & Remediation Loop (Fix Until Acceptance Criteria Pass)

เมื่อพบข้อผิดพลาดระหว่าง Phase 5 (Verify) หรือ Phase 6 (Review) ต้องดำเนินงานตามวงจร Diagnostic Loop อย่างเป็นระบบ:
`Discover -> Plan -> Protect -> Implement -> Verify -> Diagnose -> Fix -> Regression Test -> Review -> Deliver`

```mermaid
flowchart TD
    V[Verify / Test Failure] --> D[Step 1: Diagnose Root Cause]
    D --> C{Classify Failure}
    C -->|Code Defect| F1[Targeted Code Fix]
    C -->|Test Defect| F2[Update Broken/Outdated Test]
    C -->|Env Issue| F3[Isolate / Document Environment Blocker]
    C -->|Ambiguity| F4[Halt & Escalate to Lead]
    F1 --> R[Step 2: Targeted & Regression Tests]
    F2 --> R
    R --> Diff[Step 3: Review Diff & Side Effects]
    Diff --> Eval{All Criteria Pass?}
    Eval -->|No & Retries < 3| D
    Eval -->|No & Retries >= 3| Halt[HALT: Report Root Cause to Lead]
    Eval -->|Yes| Deliver[Proceed to Deliver Phase]
```

### ขั้นตอนการแก้ปัญหา (Diagnostic Steps)
1. **Evidence Collection**: อ่าน Log และ Stack Trace ฉบับเต็ม รวบรวม Error Code, Input Parameters, และพฤติกรรมจริงที่เกิดขึ้น
2. **Root Cause Isolation**: จำแนกประเภทของความผิดพลาดอย่างชัดเจน:
   - **Code Defect**: Logic ผิดพลาด, Handle Edge Case ไม่ครบ, หรือ Type Mismatch
   - **Test Defect**: Test Assertions ล้าสมัย, ข้อมูล Mock ไม่ตรงกับ Contract ปัจจุบัน, หรือ Flaky Test
   - **Environment Issue**: ฐานข้อมูลทดสอบไม่พร้อมใช้งาน, พอร์ตชน, หรือขาด Local Redis
   - **Requirement Ambiguity**: พฤติกรรมที่คาดหวังไม่ชัดเจน หรือ Acceptance Criteria ขัดแย้งกันเอง
3. **Hypothesis-Driven Fix**: กำหนดสมมติฐานการแก้ไขที่ตรวจสอบได้ แก้ไขเฉพาะจุดที่ยืนยันว่าเป็นรากเหง้าของปัญหา ห้ามแก้โค้ดแบบสุ่มเดา (Blind Trial & Error)
4. **Targeted Verification**: รันเฉพาะชุดทดสอบที่เกี่ยวข้องโดยตรงเพื่อยืนยันว่าการแก้ไขได้ผล
5. **Regression Verification**: รันชุดทดสอบข้างเคียงเพื่อป้องกันไม่ให้การแก้ไขส่งผลกระทบต่อฟีเจอร์เดิม
6. **Anti-Churn Guardrails**:
   - **ห้ามวนลูปแก้โดยไม่มีสมมติฐานใหม่**: หากพยายามแก้ไขเกิน 3 ครั้งแล้วยังไม่ผ่าน ให้หยุดการทำงาน (HALT) สรุปหลักฐาน และขอคำปรึกษาจาก Lead
   - **ห้ามซ่อน Failure**: ห้ามตัด Test Case ทิ้ง, ห้ามเพิ่ม `skip`, หรือปรับเปลี่ยนค่า Assertion ให้อ่อนลงเพื่อให้ผ่าน
   - **ห้ามเปลี่ยน Acceptance Criteria เอง**: การปรับเปลี่ยนเกณฑ์การยอมรับต้องได้รับการอนุมัติจาก Lead เท่านั้น

---

# Part 4: Project-Wide Task Discovery & Backend Domain Inventory

กรอบการสำรวจ จัดหมวดหมู่ และบันทึกสถานะ Task สำหรับสถาปัตยกรรม Backend ทั้งระบบ ครอบคลุมทุกโดเมนเพื่อไม่ให้จำกัดอยู่เฉพาะ Task ใด Task หนึ่ง:

## 1. Domain Categorization Framework

```
Backend Architecture Domains
├── INF: Infrastructure & Core Engine (Monorepo, Prisma, DB Migrations, Health, Realtime)
├── PLT: Platform Shared Modules (State Machine, Outbox, Idempotency, Rate Limit, Errors)
├── AUTH/MEM: Identity & Organization (Google Identity, Session, Company, Members, RBAC)
├── AI: Machine Learning & Assist (Model Adapter, Vertex AI, Fake LLM Fallback)
├── Business Domains: Core Workflows (Job, Application, Matching, Availability, Chat, Offer)
└── Quality & Delivery: Operational Readiness (Unit/E2E Tests, CI/CD, Security, Docker)
```

1. **INF (Infrastructure & Foundations)**:
   - สถาปัตยกรรม NestJS Monorepo, Shared Libraries (`@platform/*`, `@domain/*`)
   - ฐานข้อมูล PostgreSQL, Prisma ORM, Migration scripts, และ Connection Pooling
   - Health check endpoints (`/health/liveness`, `/health/readiness`), Graceful Shutdown
   - Realtime architecture (WebSocket Gateway, Redis Adapter)
2. **PLT (Platform Modules)**:
   - PLT-01: Core State Machine, Versioning, Status History (Lead-owned)
   - PLT-02: Transactional Outbox Pattern, Event Publishing & Relay
   - PLT-03: Idempotency Interceptor, Storage, Payload Hash, และ Recovery Path
   - PLT-04: Authorization, Role Guards, Tenant Context, และ Permission Checks
   - PLT-05: Input Validation Pipe, DTO Class Validator, และ Error Formatting
   - PLT-06: Rate Limiting Guard, Redis Token Bucket, และ In-Memory Fallback
   - PLT-07: Pub/Sub Consumer, At-least-once Processing, และ Dead Letter Queue
   - PLT-08: Audit Log Engine, Administrative Operation Tracking
3. **AUTH/MEM (Identity, Company & Access Management)**:
   - External Identity Provider integration (Google Identity Platform / Firebase Auth)
   - Session management, JWT verification, এবং Public Endpoint Access
   - Company Profiles, Membership management, Role assignment (Owner, Admin, Member)
   - Invitation workflows, Token verification, และ Expiration
4. **AI (AI Integration & Automation)**:
   - LLM Model Adapters, Vertex AI / Gemini API client integration
   - Fake/Mock LLM implementation สำหรับ Local Development และ Integration Tests
   - Prompt templates, Structured output validation, และ Error recovery
5. **Business Domains (Core Product Workflows)**:
   - **Job**: การสร้าง, ประกาศ, จัดการสถานะตำแหน่งงาน (Draft, Published, Closed)
   - **Application**: การสมัครงาน, การส่งโปรไฟล์, การติดตามสถานะใบสมัคร
   - **Matching**: การคำนวณความเหมาะสมระหว่างผู้สมัครกับตำแหน่งงาน
   - **Availability**: การจัดการตารางเวลาและความพร้อมในการทำงาน
   - **Chat**: ระบบการสื่อสารแบบ Realtime, การเก็บประวัติข้อความ, และ Moderation
   - **Offer**: การสร้างข้อเสนอจ้างงาน, การต่อรอง, และการตอบรับข้อเสนอ
6. **Quality & Delivery (ความมั่นคงและพร้อมส่งมอบ)**:
   - Unit & Integration Test Suites, API E2E Verification
   - CI/CD Pipelines (GitHub Actions, Cloud Run Deployment)
   - Security Audits (Dependency Scanning, OWASP Checks, Secret Detection)
   - Containerization (Dockerfiles, Docker Compose Environments)

## 2. Standard Task Inventory Schema
เมื่อสำรวจระบบและจัดทำรายการ Task ต้องบันทึกข้อมูลในโครงสร้างตารางมาตรฐาน:

| Attribute | คำอธิบาย |
| :--- | :--- |
| **Task ID** | รหัสงานตามโครงสร้างโดเมน เช่น `PLT-03`, `AUTH-01`, `JOB-02` |
| **Domain** | หมวดหมู่งาน (`INF`, `PLT`, `AUTH`, `AI`, `BUSINESS`, `QUALITY`) |
| **Title / Scope** | ชื่อและขอบเขตงานที่ชัดเจน พร้อมระบุไฟล์เป้าหมาย |
| **Owner** | ผู้รับผิดชอบหลัก (`Lead`, `User/Dev`, `Waiting on PO`) |
| **Current Status** | สถานะจริง (`OPEN`, `IN_PROGRESS`, `BLOCKED`, `VERIFIED_PASS`, `HISTORICAL_PASS_UNVERIFIED`) |
| **Empirical Evidence** | หลักฐานจริงจาก Source Code, Log หรือผลการทดสอบล่าสุด |
| **Dependencies** | รหัส Task หรือทรัพยากรที่ต้องเสร็จสิ้นก่อนเริ่มงาน |
| **Key Risks** | ความเสี่ยงสำคัญด้านความปลอดภัย, ข้อมูลซ้ำซ้อน, หรือ Breaking Changes |
| **Target Test Plan** | รายการชุดทดสอบที่จำเป็นต้องผ่านก่อนส่งมอบ |
| **Approval Required** | การตัดสินใจหรือการอนุมัติที่จำเป็นจาก Lead ก่อนเริ่มหรือส่งมอบ |

---

# Part 5: PromptWork Repository Rules (Historical Reference Checklist)

*ข้อความปฏิเสธความรับผิดชอบและการควบคุมสิทธิ์ (Mandatory Disclaimer & Verification Requirement):*
- รายละเอียดทั้งหมดใน Part 5 นี้เป็น **ข้อมูลอ้างอิงเชิงประวัติศาสตร์และรายการตรวจสอบ (Historical Reference & Verification Checklist)** ที่รวบรวมจากสถาปัตยกรรมและการตรวจสอบรอบก่อนหน้าของโปรเจกต์ PromptWork (`C:\Itim_Backend`)
- **ไม่ใช่สถานะปัจจุบันที่ยืนยันแล้ว**: วิศวกรและ Agent ต้องตรวจสอบข้อมูลเหล่านี้กับ Source of Truth ปัจจุบันของ Repository ก่อนนำไปใช้อ้างอิงเสมอ
- **ไม่ใช่สิทธิ์ในการแก้ไขโค้ดโดยอัตโนมัติ**: การมีข้อมูลระบุไว้ในส่วนนี้ ไม่ถือเป็นการอนุมัติให้แก้ไขโค้ด, สร้างไฟล์, หรือ Commit ใด ๆ ในโปรเจกต์ การดำเนินการแก้ไขยังคงต้องได้รับมอบหมายและอนุมัติแยกตาม Task ภายใต้กฎ Approval Scope Bounding อย่างเคร่งครัด
- **ห้ามแก้ไข Migration ที่ Apply ไปแล้ว และห้ามสรุปว่า Defect เก่ายังคงอยู่โดยไม่ได้ตรวจโค้ดปัจจุบัน**

## 1. Dynamic Repository Context Checklist (รายการตรวจสอบบริบทจริง)
ก่อนเริ่มงานใน PromptWork ต้องรันคำสั่งตรวจสอบและยืนยันข้อมูลต่อไปนี้กับโค้ดเบสจริง:
- **Git Context**: ตรวจสอบ Branch ปัจจุบัน (`git branch -vv`) และสถานะ Working Tree (`git status --porcelain=v1`) เทียบกับ Baseline
- **Service Ports**: ตรวจสอบพอร์ตบริการจริงจาก `docker-compose.yml` (ตามประวัติระบุว่า Local PostgreSQL ใช้ 5433 และ Local Redis ใช้ 6380 เพื่อเลี่ยงพอร์ตชน ต้องตรวจว่าปัจจุบันยังเป็นค่านี้หรือไม่)
- **Auth Configuration**: ตรวจสอบ `apps/api/src/main.ts` ว่ามีการเรียก `assertAuthConfig()` ก่อนการ Listen จริงหรือไม่
- **Prisma Schema & Migrations**: ตรวจสอบสถานะใน `prisma/schema.prisma` และไดเรกทอรี `prisma/migrations/` เทียบกับ Database จริง
- **Scripts & Dependencies**: ตรวจสอบ `package.json` ว่ามีคำสั่ง build, test, migrate ใดบ้าง และ dependencies ตรงกับที่ต้องใช้งานหรือไม่

## 2. Task Ownership & ขอบเขตของงาน PLT-01
1. **PLT-01 เป็นงานของ Lead โดยตรง**:
   - งานส่วน Core State Machine Engine, Schema Versioning, ตาราง `status_history` และ Migration ที่เกี่ยวข้อง (`libs/platform/state-machine/*`, `prisma/migrations/*plt01*`) ถือเป็นความรับผิดชอบของ Lead
2. **ข้อจำกัดของ Agent และ Dev**:
   - Agent และ Dev สามารถตรวจสอบโค้ดแบบ Read-Only, วิเคราะห์ Edge Cases และเสนอแนะ Test Cases หรือแนวทางการปรับปรุงในข้อความได้
   - **ห้ามแก้ไขไฟล์ Source Code, ไฟล์ Test ที่เกี่ยวข้อง (`test/unit/state-machine.unit.spec.ts`), Schema หรือ Migration ของ PLT-01 โดยไม่ได้รับอนุมัติอย่างชัดเจนจาก Lead ก่อน**
   - **ห้ามส่งมอบหรือ Commit งาน PLT-01 แทน Lead โดยพลการโดยเด็ดขาด**

## 3. PromptWork Identity & Authentication Standards (Reference Checklist)
1. **Google Identity Platform Architecture**:
   - ตรวจสอบว่าระบบยังคงมอบหมายการยืนยันตัวตนให้ Google Identity Platform (Firebase Auth) หรือไม่
   - หน้าบ้านต้องส่ง `idToken` มาให้ Backend ทำการ Verify ผ่าน `verifyIdentityToken(idToken)` จาก `@platform/authz`
   - **ห้ามรับหรือจัดเก็บรหัสผ่าน (Password)**: ฟิลด์ `password` ใน DTO ถือเป็น `@deprecated` ห้ามนำมาใช้งาน
2. **Centralized Identity Resolution**:
   - การดึงตัวตนของผู้ใช้ใน Controller ต้องผ่าน `resolveUserId(authHeader, customUserId)` จาก `@platform/authz` เท่านั้น ห้ามอ่าน Header `x-user-id` โดยตรงใน Production
3. **CORS Governance**:
   - ควบคุมผ่าน `apps/api/src/cors.ts` อ้างอิงจาก `CORS_ORIGINS` หากไม่ระบุ ระบบจะปิด CORS เพื่อความปลอดภัย
4. **Fail-Fast Security Guard on Boot**:
   - ฟังก์ชัน `assertAuthConfig()` ต้องตรวจพบและ Crash ทันทีหากไม่มี `TOKEN_SIGNING_KEY` หรือมีการเปิด `AUTH_DEV_BYPASS=true` นอกสภาพแวดล้อม Development

## 4. Database & Prisma Migration Safety (Reference Checklist)
1. **Applied Migrations Are Immutable**:
   - **ห้ามแก้ไขไฟล์ SQL หรือโฟลเดอร์ Migration ที่ถูก Apply/Deploy ไปแล้วใน `prisma/migrations/` โดยเด็ดขาด** การแก้ไขโครงสร้างต้องทำผ่าน Migration ตัวใหม่เท่านั้น
2. **การแยกความแตกต่างของ Database Environments**:
   - Local Development: ตรวจสอบการเชื่อมต่อ Local PostgreSQL และ Local Redis ตามค่าใน Docker Compose
   - Cloud Run / Cloud SQL: ใช้งานผ่าน Private IP และ VPC Connector
3. **Migration Execution Decoupling**:
   - ห้ามผูกคำสั่ง Migrate เข้ากับการสตาร์ต API Container ใน Production การ Migrate ต้องรันผ่าน Cloud Run Job แยกต่างหาก

## 5. State Machine & Optimistic Locking (Reference Checklist)
1. **Optimistic Locking via Version Column**:
   - การเปลี่ยนสถานะ Entity (`User`, `Company`, `CompanyInvite`) ต้องตรวจสอบและเพิ่มค่า `version` (`version = version + 1`) ควบคู่กับการเปลี่ยน State เสมอ
2. **Audit Trail Logging**:
   - ทุก Transition ต้องบันทึกประวัติลงตาราง `status_history` พร้อมระบุ `causedByTransitionId`
3. **Transactional Integrity**:
   - การอัปเดต State, การบันทึก `status_history`, และการสร้าง Outbox Event ต้องผูกกันภายใน `prisma.$transaction` เดียวกัน

## 6. PromptWork Technical Defect Watchlist (ต้องตรวจซ้ำกับโค้ดปัจจุบัน)
รายการข้อบกพร่องที่เคยตรวจพบในอดีต ซึ่งต้องตรวจสอบกับโค้ดปัจจุบันก่อนนำไปอ้างอิงเสมอ (ห้ามสรุปว่ายังมีอยู่โดยไม่ตรวจ):
1. **PLT-03 Idempotency Service Catch Block & Recovery**:
   - ตรวจสอบ `libs/platform/idempotency/src/idempotency.service.ts` ว่าเมื่อ `saveRecord` ล้มเหลว มีการลบ Key ทิ้งจนเปิดช่องโหว่ Replay หรือไม่ และตรวจสอบกลไก Concurrency Recovery ว่าปลอดภัยจริงหรือไม่
2. **PLT-05 Nested DTO Validation Error Reporting**:
   - ตรวจสอบ `AppValidationPipe` ว่ามีการ Traverse ข้อผิดพลาดของ Nested Object (`children`) หรือไม่ เพื่อป้องกันการคืน Error เปล่า
3. **PLT-06 Rate Limit In-Memory Fail-Open**:
   - ตรวจสอบการทำงานของ Memory Fallback ใน `RateLimitService` เมื่อไม่มี Redis ในสภาพแวดล้อม Multi-Instance

## 7. Shared Integration Files Governance
ไฟล์ที่เป็นจุดเชื่อมต่อหลักของระบบ ได้แก่ `apps/api/src/main.ts`, `apps/api/src/app.module.ts`, และ `prisma/schema.prisma` การแก้ไขต้องระมัดระวังสูงสุด แยกเฉพาะ Hunk ที่จำเป็น และส่งให้ Lead ตรวจสอบก่อนเสนอ Commit เสมอ
