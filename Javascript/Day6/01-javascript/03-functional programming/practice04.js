//1. enumeration

const GENDER = ["M", "F"];
const MARTIAL_STATUS = ["MARRIED", "DIVORCE", "SINGLE"];

//2. deklarasi array data customer
let customers = [];

//3. bikin generator sequence
let nextId = 1;

//4. function untuk input data customer

function insertCustomer(input) {
  //destructuring data input
  const {
    firstName = null,
    lastName,
    email,
    phoneNumber = null,
    creditLimit,
    dateOfBirth,
    gender = "M",
    martialStatus = "MARRIED",
    createdAt = new Date(),
    updatedAt = new Date(),
  } = input;

  // validasi data
  // CONSTRAINT NOT NULL
  if (!lastName) throw new Error("last_name tidak boleh null");
  if (!email) throw new Error("email tidak boleh null");
  //CONSTRAINT UNIQUE
  if (customers.some((e) => e.email === email))
    throw new Error(`email ${email} already exist`);
  //CONSTRAINT CHECK
  if (typeof creditLimit != "number" || creditLimit <= 0)
    throw new Error("credit limit harus > 0 dan bertipe number");
  if (creditLimit >= 1_000_000_000)
    throw new Error(`credit limit melebih NUMERIC(8,2) (numeric overflow)`);
  if (!GENDER.includes(gender))
    throw new Error(`gender tidak valid ${gender}, hanya [F=female] atau
[M=male]`);
  if (!MARITAL_STATUS.includes(maritalStatus))
    throw new Error(`marital_status tidak valid ${maritalStatus}`);
  const age = calculateAge(dateOfBirth);
  if (age < 17) throw new Error("customer under age not allowed");

  //data yang bersih bisa di populate di variabel row
  const now = new Date();
}
