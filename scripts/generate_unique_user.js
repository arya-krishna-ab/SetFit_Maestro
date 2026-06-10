// generate_unique_user.js
// Produces per-run UNIQUE new-user credentials so "new user" scenarios are not
// poisoned by a previously-registered phone/email.
//
// Maestro executes this in its JS sandbox; anything assigned to `output.*`
// becomes a flow variable usable as ${output.KEY} for the rest of the flow.
//
// Exposes:
//   output.UNIQUE_PHONE  — 10-digit number starting with 9 (passes the
//                          "valid 10-digit phone number" client validation)
//   output.UNIQUE_EMAIL  — RFC-compliant, collision-resistant test email

// Epoch ms gives time-uniqueness; a random block guards against same-ms reruns.
var stamp = String(Date.now());
var rand = String(Math.floor(Math.random() * 1000)).padStart(3, '0');

// Last 9 digits of the timestamp, prefixed with 9 → always 10 digits.
output.UNIQUE_PHONE = '9' + stamp.slice(-9);
output.UNIQUE_EMAIL = 'qa_newuser_' + stamp + rand + '@setfit-test.com';
