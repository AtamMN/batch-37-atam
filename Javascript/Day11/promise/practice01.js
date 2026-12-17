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
} from "./day12/data.js";

function getEmployeeByIdPromise(id) {
  return new Promise((resolve, reject) => {
    sleep(400).then(() => {
      const employee = employees.find((emp) => emp.id === id);

      resolve(employee);
    });
  });
}

// function getEmployeeById(id) {
//   return new Promise((resolve, reject) => {
//     sleep(400)
//       .then(() => {
//         const employee = employees.find((emp) => emp.id === id);

// //         if (!employee) {
// //           reject(new Error("Employee tidak ditemukan"));
// //           return;
// //         }

//         resolve(employee);
//       })
//       .catch((error) => {
//         reject(error);
//       });
//   });
// }
