class AppConfig {
  static const apiBase = 'https://homigo-admin-three.vercel.app';
  static const appName = 'Homigo Professional';
  static const role = 'professional';
  static const cities = ['Lahore', 'Karachi', 'Islamabad', 'Rawalpindi'];
  static const professions = ['Doctor', 'Nurse', 'Physiotherapist', 'Midwife', 'Home Care Assistant', 'Other'];
  static const specialties = {
    'Doctor': ['General Physician', 'Pediatrician', 'Cardiologist', 'Dermatologist', 'Gynecologist', 'Orthopedic'],
    'Nurse': ['General Nurse', 'Home Care Nurse', 'ICU Nurse', 'Elderly Care Nurse'],
    'Physiotherapist': ['Sports Physio', 'Neuro Physio', 'Ortho Physio', 'Geriatric Physio'],
    'Midwife': ['Midwife'],
    'Home Care Assistant': ['Home Care Assistant'],
    'Other': ['Lab Assistant'],
  };
}

class FirebaseCfg {
  static const apiKey = 'AIzaSyDsNUyZcL6-1dNLEutCT5yRZrEbl18rY6Y';
  static const authDomain = 'homigo-care-production.firebaseapp.com';
  static const projectId = 'homigo-care-production';
  static const appId = '1:401867003210:web:e02a1eab897858f8da39f3';
  static const databaseURL = 'https://homigo-care-production-default-rtdb.asia-southeast1.firebasedatabase.app';
  static const messagingSenderId = '401867003210';
  static const storageBucket = 'homigo-care-production.firebasestorage.app';
}
