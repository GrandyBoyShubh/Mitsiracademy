const {
  initializeTestEnvironment,
  assertFails,
  assertSucceeds,
} = require("@firebase/rules-unit-testing");
const { test, before, after, beforeEach } = require("node:test");
const fs = require("node:fs");

let testEnv;
const PROJECT_ID = process.env.GCP_PROJECT || "demo-no-project";
const TEACHER_UID = "teacher_mit";
const PENDING_TEACHER_UID = "teacher_pending";
const MAIN_ADMIN_UID = "main_admin_uid";
const MAIN_ADMIN_EMAIL = "akashedit11@gmail.com";
const STUDENT_A_UID = "student_aarav";
const STUDENT_B_UID = "student_diya";

const [emulatorHost, emulatorPortStr] = (
  process.env.FIRESTORE_EMULATOR_HOST || "127.0.0.1:8085"
).split(":");
const emulatorPort = parseInt(emulatorPortStr, 10);

function pastTime(msAgo = 2000) {
  return new Date(Date.now() - msAgo);
}

before(async () => {
  const rules = fs.readFileSync("./firestore.rules", "utf8");
  testEnv = await initializeTestEnvironment({
    projectId: PROJECT_ID,
    firestore: {
      rules,
      host: emulatorHost,
      port: emulatorPort,
    },
  });
});

after(async () => {
  if (testEnv) await testEnv.cleanup();
});

beforeEach(async () => {
  if (testEnv) await testEnv.clearFirestore();
});

async function seedTeacherAndStudents() {
  await testEnv.withSecurityRulesDisabled(async (ctx) => {
    const db = ctx.firestore();
    await db.collection("users").doc(TEACHER_UID).set({
      uid: TEACHER_UID,
      role: "TEACHER",
      roleStatus: "APPROVED",
      displayName: "Mit Sir",
      email: "mit@anadkat.edu",
      subjects: "Maths, Physics",
      profileComplete: true,
      alertsEnabled: true,
      createdAt: pastTime(5000),
      updatedAt: pastTime(5000),
    });
    await db.collection("users").doc(STUDENT_A_UID).set({
      uid: STUDENT_A_UID,
      role: "STUDENT",
      roleStatus: "APPROVED",
      displayName: "Aarav Patel",
      email: "aarav@example.com",
      studentPhone: "9876543210",
      parentPhone: "9876543211",
      address: "B-402 Godrej Garden City, Jagatpur, Ahmedabad",
      board: "CBSE",
      grade: 10,
      stream: "FOUNDATION",
      rollNumber: "10A-01",
      profileComplete: true,
      alertsEnabled: true,
      createdAt: pastTime(5000),
      updatedAt: pastTime(5000),
    });
    await db.collection("students").doc(STUDENT_A_UID).set({
      ownerUid: STUDENT_A_UID,
      fullName: "Aarav Patel",
      rollNumber: "10A-01",
      board: "CBSE",
      grade: 10,
      stream: "FOUNDATION",
      batchId: "class_10_cbse",
      studentPhone: "9876543210",
      parentName: "Ramesh Patel",
      parentPhone: "9876543211",
      address: "B-402 Godrej Garden City, Jagatpur, Ahmedabad",
      totalAnnualFee: 40000,
      paidFee: 20000,
      feeStatus: "PARTIAL",
      attendancePresent: 18,
      attendanceTotal: 20,
      createdAt: pastTime(5000),
      updatedAt: pastTime(5000),
    });
  });
}

test("Unauthenticated users cannot read or write any collection", async () => {
  const unauth = testEnv.unauthenticatedContext().firestore();
  await assertFails(unauth.collection("users").doc(STUDENT_A_UID).get());
  await assertFails(unauth.collection("students").get());
  await assertFails(unauth.collection("homework").get());
  await assertFails(unauth.collection("examUpdates").get());
});

test("Student onboarding requires full phone, parent phone, and full address", async () => {
  const db = testEnv.authenticatedContext(STUDENT_B_UID).firestore();
  // Missing parent phone and address -> denied
  await assertFails(
    db.collection("users").doc(STUDENT_B_UID).set({
      uid: STUDENT_B_UID,
      role: "STUDENT",
      roleStatus: "APPROVED",
      displayName: "Diya Shah",
      board: "ICSE_ISC",
      grade: 11,
      stream: "SCIENCE",
      profileComplete: true,
      alertsEnabled: true,
      createdAt: pastTime(),
      updatedAt: pastTime(),
    })
  );

  // Complete profile -> allowed
  await assertSucceeds(
    db.collection("users").doc(STUDENT_B_UID).set({
      uid: STUDENT_B_UID,
      role: "STUDENT",
      roleStatus: "APPROVED",
      displayName: "Diya Shah",
      email: "diya@example.com",
      studentPhone: "9898989898",
      parentPhone: "9898989899",
      address: "12 City Square Residency, Chandkheda, Ahmedabad",
      board: "ICSE_ISC",
      grade: 11,
      stream: "SCIENCE",
      rollNumber: "11S-05",
      profileComplete: true,
      alertsEnabled: true,
      createdAt: pastTime(),
      updatedAt: pastTime(),
    })
  );

  // Student cannot escalate their role to TEACHER on update
  await assertFails(
    db.collection("users").doc(STUDENT_B_UID).update({
      role: "TEACHER",
      updatedAt: pastTime(500),
    })
  );
});

test("Cross-user isolation: Student B cannot read Student A PII, fees, or student doc", async () => {
  await seedTeacherAndStudents();
  const studentB = testEnv.authenticatedContext(STUDENT_B_UID).firestore();
  const studentA = testEnv.authenticatedContext(STUDENT_A_UID).firestore();

  await assertFails(studentB.collection("users").doc(STUDENT_A_UID).get());
  await assertFails(studentB.collection("students").doc(STUDENT_A_UID).get());
  await assertFails(studentB.collection("students").get());

  // Student A can query their own student doc
  await assertSucceeds(
    studentA.collection("students").where("ownerUid", "==", STUDENT_A_UID).get()
  );

  // Student A cannot spoof their own paidFee
  await assertFails(
    studentA.collection("students").doc(STUDENT_A_UID).update({
      paidFee: 40000,
      feeStatus: "PAID",
      updatedAt: pastTime(500),
    })
  );
});

test("Teacher can create batches, homework with chunks, fee receipts, and exam updates", async () => {
  await seedTeacherAndStudents();
  const teacher = testEnv.authenticatedContext(TEACHER_UID).firestore();
  const studentA = testEnv.authenticatedContext(STUDENT_A_UID).firestore();

  await assertSucceeds(
    teacher.collection("batches").doc("class_10_cbse").set({
      name: "Class 10 Boards • CBSE",
      board: "CBSE",
      grade: 10,
      stream: "FOUNDATION",
      schedule: "Mon–Sat 5:45 PM",
      subjects: "Maths, Science",
      teacherUid: TEACHER_UID,
      createdAt: pastTime(),
      updatedAt: pastTime(),
    })
  );

  await assertSucceeds(
    teacher.collection("homework").doc("hw_1").set({
      title: "Quadratic Equations Sheet",
      instructions: "Solve all 10 sums and upload PDF.",
      subject: "Mathematics",
      batchId: "class_10_cbse",
      board: "CBSE",
      grade: 10,
      stream: "FOUNDATION",
      dueDate: "2026-12-25",
      submissionType: "HOME_PDF_REQUIRED",
      attachmentName: "worksheet.jpg",
      attachmentMimeType: "image/jpeg",
      attachmentSizeBytes: 120000,
      attachmentChunkCount: 1,
      authorUid: TEACHER_UID,
      authorName: "Mit Sir",
      createdAt: pastTime(),
      updatedAt: pastTime(),
    })
  );

  await assertSucceeds(
    teacher.collection("homework").doc("hw_1").collection("chunks").doc("chunk_0").set({
      index: 0,
      data: "AAAA",
      ownerUid: TEACHER_UID,
      createdAt: pastTime(),
    })
  );

  // Student CANNOT create homework
  await assertFails(
    studentA.collection("homework").doc("hw_fake").set({
      title: "Fake HW",
      instructions: "Nope",
      subject: "Maths",
      board: "CBSE",
      grade: 10,
      stream: "FOUNDATION",
      dueDate: "2026-12-25",
      submissionType: "NOTEBOOK_ONLY",
      attachmentSizeBytes: 0,
      attachmentChunkCount: 0,
      authorUid: STUDENT_A_UID,
      authorName: "Aarav",
      createdAt: pastTime(),
      updatedAt: pastTime(),
    })
  );

  // Immutable fee receipt created by teacher
  await assertSucceeds(
    teacher.collection("feePayments").doc("pay_1").set({
      studentId: STUDENT_A_UID,
      studentOwnerUid: STUDENT_A_UID,
      studentName: "Aarav Patel",
      batchId: "class_10_cbse",
      amountInr: 10000,
      paymentMode: "UPI",
      installmentLabel: "Installment 2",
      receiptNumber: "AA-123456",
      recordedByUid: TEACHER_UID,
      paidAt: pastTime(),
    })
  );
  // Receipts are immutable
  await assertFails(teacher.collection("feePayments").doc("pay_1").delete());
});

test("Homework PDF submission enforces PDF MIME type and cross-student privacy", async () => {
  await seedTeacherAndStudents();
  const teacher = testEnv.authenticatedContext(TEACHER_UID).firestore();
  const studentA = testEnv.authenticatedContext(STUDENT_A_UID).firestore();
  const studentB = testEnv.authenticatedContext(STUDENT_B_UID).firestore();

  const subId = `hw_1_${STUDENT_A_UID}`;

  // Reject non-PDF MIME type
  await assertFails(
    studentA.collection("homeworkSubmissions").doc(subId).set({
      homeworkId: "hw_1",
      batchId: "class_10_cbse",
      studentId: STUDENT_A_UID,
      studentOwnerUid: STUDENT_A_UID,
      studentName: "Aarav Patel",
      fileName: "hack.exe",
      mimeType: "application/octet-stream",
      fileSizeBytes: 5000,
      chunkCount: 1,
      status: "SUBMITTED",
      submittedAt: pastTime(),
      updatedAt: pastTime(),
    })
  );

  // Valid PDF submission succeeds
  await assertSucceeds(
    studentA.collection("homeworkSubmissions").doc(subId).set({
      homeworkId: "hw_1",
      batchId: "class_10_cbse",
      studentId: STUDENT_A_UID,
      studentOwnerUid: STUDENT_A_UID,
      studentName: "Aarav Patel",
      rollNumber: "10A-01",
      fileName: "aarav_hw1.pdf",
      mimeType: "application/pdf",
      fileSizeBytes: 42000,
      chunkCount: 1,
      studentNote: "Done all 10 questions",
      status: "SUBMITTED",
      submittedAt: pastTime(),
      updatedAt: pastTime(),
    })
  );

  await assertSucceeds(
    studentA.collection("homeworkSubmissions").doc(subId).collection("chunks").doc("chunk_0").set({
      index: 0,
      data: "JVBERi0xLjQ=",
      ownerUid: STUDENT_A_UID,
      createdAt: pastTime(),
    })
  );

  // Student B cannot read Student A's submission or PDF chunk
  await assertFails(studentB.collection("homeworkSubmissions").doc(subId).get());
  await assertFails(
    studentB.collection("homeworkSubmissions").doc(subId).collection("chunks").doc("chunk_0").get()
  );

  // Teacher can review & give feedback
  await assertSucceeds(
    teacher.collection("homeworkSubmissions").doc(subId).update({
      status: "REVIEWED",
      teacherFeedback: "Well solved! Neat steps.",
      reviewedAt: pastTime(500),
      updatedAt: pastTime(500),
    })
  );
});

test("Future timestamps are rejected across collections", async () => {
  const db = testEnv.authenticatedContext(TEACHER_UID).firestore();
  await assertFails(
    db.collection("users").doc(TEACHER_UID).set({
      uid: TEACHER_UID,
      role: "TEACHER",
      roleStatus: "PENDING",
      displayName: "Future Teacher",
      profileComplete: true,
      alertsEnabled: true,
      createdAt: new Date(Date.now() + 60000),
      updatedAt: new Date(Date.now() + 60000),
    })
  );
});

test("Teacher access gate: non-admin teachers require Main Admin approval", async () => {
  await seedTeacherAndStudents();
  const pendingDb = testEnv.authenticatedContext(PENDING_TEACHER_UID, {
    email: "applicant@example.com",
    email_verified: true,
  }).firestore();
  const spoofedAdminDb = testEnv.authenticatedContext("spoof_uid", {
    email: MAIN_ADMIN_EMAIL,
    email_verified: false,
  }).firestore();
  const mainAdminDb = testEnv.authenticatedContext(MAIN_ADMIN_UID, {
    email: MAIN_ADMIN_EMAIL,
    email_verified: true,
    firebase: { sign_in_provider: "google.com" },
  }).firestore();

  // Non-admin cannot self-approve TEACHER on create
  await assertFails(
    pendingDb.collection("users").doc(PENDING_TEACHER_UID).set({
      uid: PENDING_TEACHER_UID,
      role: "TEACHER",
      roleStatus: "APPROVED",
      displayName: "Sneaky Teacher",
      email: "applicant@example.com",
      subjects: "Maths",
      profileComplete: true,
      alertsEnabled: true,
      createdAt: pastTime(),
      updatedAt: pastTime(),
    })
  );

  // Non-admin can create TEACHER only as PENDING
  await assertSucceeds(
    pendingDb.collection("users").doc(PENDING_TEACHER_UID).set({
      uid: PENDING_TEACHER_UID,
      role: "TEACHER",
      roleStatus: "PENDING",
      displayName: "New Faculty",
      email: "applicant@example.com",
      subjects: "Chemistry",
      profileComplete: true,
      alertsEnabled: true,
      createdAt: pastTime(),
      updatedAt: pastTime(),
    })
  );

  // Pending teacher cannot read students or post homework
  await assertFails(pendingDb.collection("students").get());
  await assertFails(pendingDb.collection("users").doc(STUDENT_A_UID).get());
  await assertFails(
    pendingDb.collection("homework").doc("hw_unauth").set({
      title: "Blocked HW",
      instructions: "Should fail",
      subject: "Chemistry",
      board: "CBSE",
      grade: 11,
      stream: "SCIENCE",
      dueDate: "2026-12-25",
      submissionType: "NOTEBOOK_ONLY",
      attachmentSizeBytes: 0,
      attachmentChunkCount: 0,
      authorUid: PENDING_TEACHER_UID,
      authorName: "New Faculty",
      createdAt: pastTime(),
      updatedAt: pastTime(),
    })
  );

  // Pending teacher cannot self-approve via update
  await assertFails(
    pendingDb.collection("users").doc(PENDING_TEACHER_UID).update({
      roleStatus: "APPROVED",
      updatedAt: pastTime(500),
    })
  );

  // Spoofed unverified admin email cannot approve teachers or read students
  await assertFails(spoofedAdminDb.collection("students").get());
  await assertFails(
    spoofedAdminDb.collection("users").doc(PENDING_TEACHER_UID).update({
      roleStatus: "APPROVED",
      updatedAt: pastTime(500),
    })
  );

  // Verified Main Admin can list requests and approve the teacher
  await assertSucceeds(mainAdminDb.collection("users").where("role", "==", "TEACHER").get());
  await assertSucceeds(
    mainAdminDb.collection("users").doc(PENDING_TEACHER_UID).update({
      roleStatus: "APPROVED",
      updatedAt: pastTime(500),
    })
  );

  // Once approved by Main Admin, teacher can read students and post homework
  await assertSucceeds(pendingDb.collection("students").get());
  await assertSucceeds(
    pendingDb.collection("homework").doc("hw_approved").set({
      title: "Organic Chemistry Sheet",
      instructions: "Solve page 1.",
      subject: "Chemistry",
      board: "CBSE",
      grade: 11,
      stream: "SCIENCE",
      dueDate: "2026-12-25",
      submissionType: "NOTEBOOK_ONLY",
      attachmentSizeBytes: 0,
      attachmentChunkCount: 0,
      authorUid: PENDING_TEACHER_UID,
      authorName: "New Faculty",
      createdAt: pastTime(),
      updatedAt: pastTime(),
    })
  );
});

test("Fresh student registration can preflight-get non-existent student and submission docs then batch-create", async () => {
  const newUid = "freshStudent123";
  const db = testEnv.authenticatedContext(newUid, {
    email: "fresh@student.com",
    email_verified: true,
  }).firestore();

  // Exact sequence from AcademyRepository.saveStudentProfileAndEnrollment
  const existingSnap = await assertSucceeds(db.collection("students").doc(newUid).get());
  if (existingSnap.exists) throw new Error("Expected student doc not to exist yet");

  // Other student still cannot probe non-existent doc of another uid
  const otherDb = testEnv.authenticatedContext(STUDENT_B_UID).firestore();
  await assertFails(otherDb.collection("students").doc(newUid).get());

  const batch = db.batch();
  batch.set(db.collection("users").doc(newUid), {
    uid: newUid,
    role: "STUDENT",
    roleStatus: "APPROVED",
    displayName: "Riya Desai",
    email: "fresh@student.com",
    studentPhone: "9876543210",
    parentPhone: "9876543211",
    address: "A-101 Godrej Garden City, Jagatpur, Ahmedabad",
    board: "CBSE",
    grade: 10,
    stream: "FOUNDATION",
    rollNumber: "",
    profileComplete: true,
    alertsEnabled: true,
    createdAt: pastTime(),
    updatedAt: pastTime(),
  });
  batch.set(db.collection("students").doc(newUid), {
    ownerUid: newUid,
    fullName: "Riya Desai",
    rollNumber: "",
    board: "CBSE",
    grade: 10,
    stream: "FOUNDATION",
    batchId: "",
    studentPhone: "9876543210",
    parentName: "",
    parentPhone: "9876543211",
    address: "A-101 Godrej Garden City, Jagatpur, Ahmedabad",
    totalAnnualFee: 0,
    paidFee: 0,
    feeStatus: "PENDING",
    attendancePresent: 0,
    attendanceTotal: 0,
    createdAt: pastTime(),
    updatedAt: pastTime(),
  });
  await assertSucceeds(batch.commit());

  // Exact preflight-get from submitHomeworkPdf on first upload
  const subSnap = await assertSucceeds(db.collection("homeworkSubmissions").doc(`hw_1_${newUid}`).get());
  if (subSnap.exists) throw new Error("Expected submission doc not to exist yet");
  await assertFails(otherDb.collection("homeworkSubmissions").doc(`hw_1_${newUid}`).get());
});

test("Password provider cannot impersonate Main Admin and username accounts register as students", async () => {
  await seedTeacherAndStudents();
  const passwordAdminSpoof = testEnv.authenticatedContext("pw_admin_spoof", {
    email: MAIN_ADMIN_EMAIL,
    email_verified: true,
    firebase: { sign_in_provider: "password" },
  }).firestore();
  const googleMainAdmin = testEnv.authenticatedContext(MAIN_ADMIN_UID, {
    email: MAIN_ADMIN_EMAIL,
    email_verified: true,
    firebase: { sign_in_provider: "google.com" },
  }).firestore();
  const usernameStudentUid = "user_aarav_pw";
  const usernameStudent = testEnv.authenticatedContext(usernameStudentUid, {
    email: "aarav.patel@users.anadkatacademy.app",
    email_verified: false,
    firebase: { sign_in_provider: "password" },
  }).firestore();

  // Even if email_verified were true, password provider CANNOT act as Main Admin
  await assertFails(passwordAdminSpoof.collection("students").get());
  await assertSucceeds(googleMainAdmin.collection("students").get());

  // Username-registered student can preflight-get and register cleanly
  await assertSucceeds(usernameStudent.collection("students").doc(usernameStudentUid).get());
  const batch = usernameStudent.batch();
  batch.set(usernameStudent.collection("users").doc(usernameStudentUid), {
    uid: usernameStudentUid,
    role: "STUDENT",
    roleStatus: "APPROVED",
    displayName: "Aarav Patel",
    email: "aarav.patel@users.anadkatacademy.app",
    studentPhone: "9898012345",
    parentPhone: "9898012346",
    address: "15 City Square, Jagatpur, Ahmedabad",
    board: "CBSE",
    grade: 9,
    stream: "FOUNDATION",
    rollNumber: "",
    profileComplete: true,
    alertsEnabled: true,
    createdAt: pastTime(),
    updatedAt: pastTime(),
  });
  batch.set(usernameStudent.collection("students").doc(usernameStudentUid), {
    ownerUid: usernameStudentUid,
    fullName: "Aarav Patel",
    rollNumber: "",
    board: "CBSE",
    grade: 9,
    stream: "FOUNDATION",
    batchId: "",
    studentPhone: "9898012345",
    parentName: "",
    parentPhone: "9898012346",
    address: "15 City Square, Jagatpur, Ahmedabad",
    totalAnnualFee: 0,
    paidFee: 0,
    feeStatus: "PENDING",
    attendancePresent: 0,
    attendanceTotal: 0,
    createdAt: pastTime(),
    updatedAt: pastTime(),
  });
  await assertSucceeds(batch.commit());
});

test("Branch validation and branch-specific batches (GGC, Gota, New Ranip)", async () => {
  await seedTeacherAndStudents();
  const teacher = testEnv.authenticatedContext(TEACHER_UID).firestore();
  const gotaUid = "student_gota_11_gseb";
  const gotaStudent = testEnv.authenticatedContext(gotaUid).firestore();

  // Separate 11th GSEB batches per branch all succeed
  for (const [id, branch, label] of [
    ["class_11_sci_gseb_ggc", "GGC", "GGC"],
    ["class_11_sci_gseb_gota", "GOTA", "Gota"],
    ["class_11_sci_gseb_new_ranip", "NEW_RANIP", "New Ranip"],
  ]) {
    await assertSucceeds(
      teacher.collection("batches").doc(id).set({
        name: `Class 11 Science • GSEB (${label})`,
        board: "GSEB",
        grade: 11,
        stream: "SCIENCE",
        branch,
        schedule: "Mon–Sat 5:45 PM",
        subjects: "Physics, Chemistry, Maths / Biology",
        teacherUid: TEACHER_UID,
        createdAt: pastTime(),
        updatedAt: pastTime(),
      })
    );
  }

  // Invalid branch value rejected on batches
  await assertFails(
    teacher.collection("batches").doc("class_11_sci_gseb_bad").set({
      name: "Class 11 Science • GSEB (Unknown)",
      board: "GSEB",
      grade: 11,
      stream: "SCIENCE",
      branch: "INVALID_BRANCH",
      schedule: "Mon–Sat 5:45 PM",
      subjects: "Physics, Chemistry",
      teacherUid: TEACHER_UID,
      createdAt: pastTime(),
      updatedAt: pastTime(),
    })
  );

  // Student registering for Gota branch saves cleanly
  const okBatch = gotaStudent.batch();
  okBatch.set(gotaStudent.collection("users").doc(gotaUid), {
    uid: gotaUid,
    role: "STUDENT",
    roleStatus: "APPROVED",
    displayName: "Krish Mehta",
    email: "krish@example.com",
    studentPhone: "9898111222",
    parentPhone: "9898111223",
    address: "B-304 Shukan Gold, Gota, Ahmedabad",
    board: "GSEB",
    grade: 11,
    stream: "SCIENCE",
    branch: "GOTA",
    rollNumber: "",
    profileComplete: true,
    alertsEnabled: true,
    createdAt: pastTime(),
    updatedAt: pastTime(),
  });
  okBatch.set(gotaStudent.collection("students").doc(gotaUid), {
    ownerUid: gotaUid,
    fullName: "Krish Mehta",
    rollNumber: "",
    board: "GSEB",
    grade: 11,
    stream: "SCIENCE",
    branch: "GOTA",
    batchId: "class_11_sci_gseb_gota",
    studentPhone: "9898111222",
    parentName: "",
    parentPhone: "9898111223",
    address: "B-304 Shukan Gold, Gota, Ahmedabad",
    totalAnnualFee: 0,
    paidFee: 0,
    feeStatus: "PENDING",
    attendancePresent: 0,
    attendanceTotal: 0,
    createdAt: pastTime(),
    updatedAt: pastTime(),
  });
  await assertSucceeds(okBatch.commit());

  // Invalid branch rejected on user update and student update
  await assertFails(
    gotaStudent.collection("users").doc(gotaUid).update({
      branch: "SOLA",
      updatedAt: pastTime(500),
    })
  );
  await assertFails(
    gotaStudent.collection("students").doc(gotaUid).update({
      branch: "SOLA",
      updatedAt: pastTime(500),
    })
  );
});
