import {
  employees,
  sleep,
  attendances,
  businessTrips,
  medicalClaims,
  medicalPolicy,
  taxProfiles,
  ptkpTable,
  taxBrackets,
} from "./data.js";

// === Proses Ambil Data ===
async function getEmployeeById(id) {
  await sleep(400);
  return employees.find((emp) => emp.id === id);
}

async function getAttendance(employeeId, period) {
  await sleep(300);
  return attendances.find(
    (attendance) =>
      attendance.employeeId === employeeId && attendance.period === period,
  );
}

// hanya status COMPLETED pada periode berjalan yang dibayar
async function getEmployeeBusinessTrips(employeeId, period) {
  await sleep(400);
  return businessTrips.filter(
    (trip) =>
      trip.employeeId === employeeId &&
      trip.status === "COMPLETED" &&
      isInPeriod(trip.startDate, period),
  );
}
// MEDICAL: klaim reimburse. Hanya APPROVED yang dihitung, dengan plafon per jenis klaim.
async function getMedicalClaims(employeeId, period) {
  await sleep(300);
  return medicalClaims.filter(
    (claim) =>
      claim.employeeId === employeeId &&
      claim.status === "APPROVED" &&
      isInPeriod(claim.claimDate, period),
  );
}

async function getTaxProfile(employeeId) {
  await sleep(300);
  return taxProfiles.find((profile) => profile.employeeId === employeeId);
}

//=== Logic Process ===

// 1. ABSENSI: ringkasan per karyawan per periode.
// hadir + sakit + cuti + alpha harus sama dengan hariKerja.
// Hanya alpha yang memotong gaji (gaji / hariKerja x alpha).
async function calculateAbsensi(employeeId, period) {
  const [attendance, employee] = await Promise.all([
    getAttendance(employeeId, period),
    getEmployeeById(employeeId),
  ]);

  if (!attendance) throw Error("Tidak ada data Attendance");
  if (!employee) throw Error("Tidak ada data Employee");

  if (
    attendance.hariKerja !==
    attendance.hadir + attendance.sakit + attendance.cuti + attendance.alpha
  )
    throw Error(
      `jumlah absensi dari employeeId: ${employeeId} tidak sama dengan hari kerja.`,
    );

  const potonganAlpha =
    attendance.hariKerja > 0
      ? Math.round((employee.salary / attendance.hariKerja) * attendance.alpha)
      : 0;

  const gajiSetelahPotongan = employee.salary - potonganAlpha;

  return {
    employeeId,
    employeeName: employee.name,
    basicSalary: employee.salary,
    attendanceDeduction: potonganAlpha,
    salaryAfterAttendanceDeduction: gajiSetelahPotongan,
  };
}

// 2. PERJALANAN DINAS: hanya status COMPLETED pada periode berjalan yang dibayar.
// Total = (jumlah hari x uang harian) + transport + akomodasi.
async function calculateBusinessTrip(employeeId, period) {
  const trips = await getEmployeeBusinessTrips(employeeId, period);

  const totalBusinessTrip = trips.reduce((total, trip) => {
    const dailyTotal =
      getDays(trip.startDate, trip.endDate) * trip.dailyAllowance;
    return total + dailyTotal + trip.transportCost + trip.accommodationCost;
  }, 0);

  return {
    employeeId,
    employeeBusinessTrip: totalBusinessTrip,
  };
}

// 3. MEDICAL: klaim reimburse. Hanya APPROVED yang dihitung, dengan plafon per jenis klaim.
// Selain itu ada iuran BPJS Kesehatan (potongan): 1% dari gaji, dasar maksimal Rp12.000.000.
async function calculateMedical(employeeId, period) {
  const [employee, claims] = await Promise.all([
    getEmployeeById(employeeId),
    getMedicalClaims(employeeId, period),
  ]);

  const totalMedical = claims.reduce((total, claim) => {
    const cap = medicalPolicy.caps[claim.type];
    if (cap === undefined)
      throw new Error(`Medical cap untuk ${claim.type} tidak ada`);

    return total + Math.min(claim.amount, cap);
  }, 0);

  //1% dari gaji, dasar maksimal Rp12.000.000
  const iuranBpjsMax = Math.min(
    employee.salary,
    medicalPolicy.bpjsKesehatanMaxBase,
  );
  const totalBPJS = Math.round(iuranBpjsMax * medicalPolicy.bpjsKesehatanRate);
  return {
    employeeId,
    employeeMedical: totalMedical,
    employeeBPJS: totalBPJS,
  };
}

// 4. PAJAK PPh 21 (disederhanakan untuk pembelajaran, BUKAN acuan pajak resmi).
// Metode: penghasilan bulanan x 12, dikurangi biaya jabatan (5%, maks Rp6.000.000/tahun)
// dan PTKP, lalu tarif progresif. Tanpa NPWP: tarif ditambah 20%.
function calculateProgresiveTax(pkp) {
  let annualTax = 0;
  let previousLimit = 0;

  for (const bracket of taxBrackets) {
    const taxableAmount = Math.max(
      0,
      Math.min(pkp, bracket.upTo) - previousLimit,
    );
    annualTax += taxableAmount * bracket.rate;
    if (pkp <= bracket.upTo) {
      break;
    }
    previousLimit = bracket.upTo;
  }
  return annualTax;
}

async function calculateTaxPPH(employeeId, attendanceResult) {
  const empProfile = await getTaxProfile(employeeId);
  if (!empProfile) {
    throw new Error("Tax profile tidak ditemukan");
  }
  const ptkp = ptkpTable[empProfile.ptkpStatus];
  if (ptkp === undefined)
    throw new Error(
      `PTKP status ${empProfile.ptkpStatus} dari ${employeeId} tidak ditemukan`,
    );

  // gaji tahunan yang telah dipotong absensi
  const gajiTahunan = attendanceResult.salaryAfterAttendanceDeduction * 12;
  // dikurangi biaya jabatan (5%, maks Rp6.000.000/tahun)
  const biayaJabatan = Math.min(gajiTahunan * 0.05, 6_000_000);
  // penghasilan kena pajak
  const pkp = Math.max(0, gajiTahunan - biayaJabatan - ptkp);
  // pajak progresif tahunan
  let pphTahunan = calculateProgresiveTax(pkp);
  // Tanpa NPWP: tarif ditambah 20%.
  if (!empProfile.hasNpwp) {
    pphTahunan *= 1.2;
  }
  // pajak bulanan
  const pajakBulanan = Math.round(pphTahunan / 12);
  return {
    employeeId,
    employeePPH: pajakBulanan,
  };
}

// === Helper function ===
function parseDate(date) {
  if (typeof date !== "string" || !/^\d{4}-\d{2}-\d{2}$/.test(date)) {
    throw new Error("Format tanggal harus YYYY-MM-DD");
  }

  const timestamp = Date.parse(`${date}T00:00:00.000Z`);

  if (
    Number.isNaN(timestamp) ||
    new Date(timestamp).toISOString().slice(0, 10) !== date
  ) {
    throw new Error("Tanggal tidak valid");
  }

  return timestamp;
}

function isInPeriod(date, period) {
  parseDate(date);
  return date.slice(0, 7) === period;
}

function getDays(startDate, endDate) {
  const start = parseDate(startDate);
  const end = parseDate(endDate);

  if (end < start) throw new Error("End date tidak boleh sebelum start date");

  const difference = end - start;
  return difference / (1000 * 60 * 60 * 24) + 1;
}

// === Eksekusi ===
async function findEmployee(employeeId, period) {
  const attendanceAndTax = (async () => {
    const attendance = await calculateAbsensi(employeeId, period);
    const tax = await calculateTaxPPH(employeeId, attendance);
    return {
      attendance,
      tax,
    };
  })();

  const [attendanceTaxResult, businessTrip, medical] = await Promise.all([
    attendanceAndTax,
    calculateBusinessTrip(employeeId, period),
    calculateMedical(employeeId, period),
  ]);

  return generatePayroll({
    attendance: attendanceTaxResult.attendance,
    tax: attendanceTaxResult.tax,
    businessTrip,
    medical,
  });
}

function generatePayroll({ attendance, tax, businessTrip, medical }) {
  const basicSalary = attendance.basicSalary;
  const attendanceDeduction = attendance.attendanceDeduction;
  const totalBusinessTrip = businessTrip.employeeBusinessTrip;
  const totalMedical = medical.employeeMedical;
  const totalBPJS = medical.employeeBPJS;
  const totalPPH = tax.employeePPH;
  const gajiKotor = basicSalary + totalBusinessTrip + totalMedical - attendanceDeduction;
  const totalPayroll = gajiKotor - totalBPJS - totalPPH ;

  // Gaji + perjalanan dinas + medical reimbursement - potongan absensi - BPJS - PPH
  // const totalPayroll =
  //   basicSalary +
  //   totalBusinessTrip +
  //   totalMedical -
  //   attendanceDeduction -
  //   totalBPJS -
  //   totalPPH;

  return {
    employeeId: attendance.employeeId,
    employeeName: attendance.employeeName,
    basicSalary,
    totalBusinessTrip,
    totalMedical,
    totalAttendanceDeduction: attendanceDeduction,
    totalBPJS,
    totalPPH,
    totalPayroll,
  };
}

function generatePayrollSummary(period, payrolls) {
  const totals = payrolls.reduce(
    (acc, payroll) => {
      acc.totalBasicSalary += payroll.basicSalary;
      acc.totalBusinessTrip += payroll.totalBusinessTrip;
      acc.totalMedical += payroll.totalMedical;

      acc.totalAttendanceDeduction += payroll.totalAttendanceDeduction;

      acc.totalBPJS += payroll.totalBPJS;
      acc.totalPPH += payroll.totalPPH;
      acc.totalPayroll += payroll.totalPayroll;

      return acc;
    },
    {
      totalBasicSalary: 0,
      totalBusinessTrip: 0,
      totalMedical: 0,
      totalAttendanceDeduction: 0,
      totalBPJS: 0,
      totalPPH: 0,
      totalPayroll: 0,
    },
  );

  return {
    period,
    totalEmployee: payrolls.length,
    ...totals,
  };
}

// === main call ===
async function main(period) {
  try {
    console.log(`Start Payroll Report: ${period}`);

    const payrolls = await Promise.all(
      employees.map((employee) => findEmployee(employee.id, period)),
    );
    // console.table(employees)

    const summary = generatePayrollSummary(period, payrolls);

    console.log(summary);
    
    return {
      payrolls,
      summary,
    };
  } catch (error) {
    console.error("PAYROLL ERROR:", error.message);
  }
}

main("2026-11");
