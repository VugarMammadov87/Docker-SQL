// mvugar_init/mongo/init.js

db = db.getSiblingDB("mvugar_db")

// USERS collection
db.users.insertMany([
  { name: "Vuqar", role: "Data Engineer", age: 29 },
  { name: "Aysel", role: "Data Analyst", age: 27 },
  { name: "Murad", role: "Backend Dev", age: 31 }
])

// FLIGHTS collection
db.flights.insertMany([
  { flight_no: "J276", from: "GYD", to: "IST", price: 120 },
  { flight_no: "J277", from: "IST", to: "GYD", price: 115 },
  { flight_no: "J500", from: "GYD", to: "DXB", price: 220 }
])

print("MongoDB initialized with sample data ✅")