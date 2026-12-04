//A. Memodelkan tabel employees pada javascript
//1. deklarasikan variabel employees
let employees = [];

//2. bentuk untuk employee 1-5
const emp1 = {
  first_name: "Steven",
  last_name: "King",
  email: "steven.king@acme.us",
  phone_number: "5151234567",
  hire_date: new Date("1987-06-17"),
  salary: 24000,
  employment_status: "ACTIVE",
  employment_type: "PERMANENT",
  created_at: new Date(),
  updated_at: new Date(),
};

const emp2 = {
  first_name: "Neena",
  last_name: "Kochhar",
  email: "neena.kochhar@acme.us",
  phone_number: "515.123.4568",
  hire_date: new Date("1989-09-21"),
  salary: 17000,
  employment_status: "ACTIVE",
  employment_type: "PERMANENT",
  created_at: new Date(),
  updated_at: new Date(),
};

const emp3 = {
  first_name: "Lex",
  last_name: "De Haan",
  email: "lex.de.haan@acme.us",
  phone_number: "515.123.4569",
  hire_date: new Date("1993-01-13"),
  salary: 17000,
  employment_status: "ACTIVE",
  employment_type: "PERMANENT",
  created_at: new Date(),
  updated_at: new Date(),
};

const emp4 = {
  first_name: "Alexander",
  last_name: "Hunold",
  email: "alexander.hunold@acme.us",
  phone_number: "590.423.4567",
  hire_date: new Date("1990-01-03"),
  salary: 9000,
  employment_status: "ACTIVE",
  employment_type: "PERMANENT",
  created_at: new Date(),
  updated_at: new Date(),
};

const emp5 = {
  first_name: "Bruce",
  last_name: "Ernst",
  email: "bruce.ernst@acme.us",
  phone_number: "590.423.4568",
  hire_date: new Date("1991-05-21"),
  salary: 6000,
  employment_status: "ACTIVE",
  employment_type: "PERMANENT",
  created_at: new Date(),
  updated_at: new Date(),
};

//B. buat function insertEmployee
//1. Enumerasi Kolom yang perlu diberikan value template.
const EMPLOYMENT_STATUS = ["ACTIVE", "INACTIVE"];
const EMPLOYMENT_TYPE = ["PERMANENT", "CONTRACT"];

//2. deklarasi variabel untuk generate sequence
let nextId = 1;

//3. buat parameter input dan validation untuk function inserEmployee
function insertEmployee(input) {
  const {
    first_name,
    last_name,
    email,
    phone_number = null,
    hire_date = new Date(),
    salary,
    employment_status = "ACTIVE",
    employment_type = "PERMANENT",
    created_at = new Date(),
    updated_at = new Date(),
  } = input;

  // CONSTRAINT NOT NULL
  if (!first_name) throw new Error("first_name tidak boleh null");
  if (!last_name) throw new Error("last_name tidak boleh null");
  if (!email) throw new Error("email tidak boleh null");

  //CONSTRAINT UNIQUE
  if (employees.some((e) => e.email === email))
    throw new Error(`email ${email} already exist`);

  //CONSTRAINT CHECK
  if (typeof salary != "number" || salary <= 0)
    throw new Error(`tipe data salary harus NUMBER dan salary > 0`);
  if (!EMPLOYMENT_STATUS.includes(employment_status))
    throw new Error(`status employee ${employment_status} tidak valid`);
  if (!EMPLOYMENT_TYPE.includes(employment_type))
    throw new Error(`tipe employee ${employment_type} tidak valid`);

  const now = new Date();

  const row = {
    employee_id: nextId++,
    first_name: first_name,
    last_name: last_name,
    email: email,
    phone_number: phone_number,
    hire_date: hire_date,
    salary: salary,
    employment_status: employment_status,
    employment_type: employment_type,
    created_at: now,
    updated_at: updated_at,
  };
  employees.push(row);
  return row;
}

//4. Populate variabel Employees
const employeeData = [emp1, emp2, emp3, emp4, emp5];

for (const employee of employeeData) {
  try {
    insertEmployee(employee);
  } catch (error) {
    console.log(error.message);
  }
}
// console.log(employees);

//C. Implementasi functional programming JS dari SQL
// 1. SELECT first_name || ' ' || last_name AS full_name, email, salary FROM
// employees;
const viewEmp = employees.map((e) => ({
  full_name: `${e.first_name ?? ""} ${e.last_name}`.trim(),
  email: e.email,
  salary: e.salary,
}));
// console.table(viewEmp)

//2. SELECT * FROM employees WHERE salary > 120000;
const viewSalary = employees.filter((e) => e.salary > 12000);
// console.table(viewSalary)

//3. SELECT * FROM employees
// WHERE department_id = 2 AND employment_status = 'ACTIVE' AND salary
// BETWEEN 140000 AND 160000;
const viewByDepartment = employees.filter(
  (e) =>
    e.department_id == 2 &&
    e.employment_status == "ACTIVE" &&
    e.salary >= 140000 &&
    e.salary <= 160000,
);

//4. SELECT * FROM employees WHERE manager_id IS NULL;
const viewByManager = employees.filter((e) => e.manager_id === null);

//5. SELECT * FROM employees ORDER BY salary DESC, last_name ASC;
const viewSalaryOrder = employees.toSorted(
  (a, b) => b.salary - a.salary || a.last_name.localeCompare(b.last_name),
);

//6. SELECT * FROM employees ORDER BY employee_id LIMIT 3 OFFSET 3;
const viewLimitEmployee = employees
  .toSorted((a, b) => a.employee_id - b.employee_id)
  .slice(3, 6);

// 7. SELECT MAX(salary) FROM employees;
// SELECT * FROM employees WHERE salary = (SELECT MAX(salary) FROM
// employees);
const viewMaxSalary = Math.max(...employees.map((e) => e.salary));

//8. SELECT COUNT(*), SUM(salary), AVG(salary) FROM employees WHERE
// employment_status = 'ACTIVE';
const activeEmployees = employees.filter(
  (e) => e.employment_status == "ACTIVE",
);
const count = activeEmployees.length;
const sum = activeEmployees.reduce((total, e) => total + e.salary, 0);
const avg = sum / count;
const viewCalcActiveEmp = {
  count: count,
  sum: sum,
  avg: avg,
};
// console.log(viewCalcActiveEmp);
