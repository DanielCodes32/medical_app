class Apis {
  static const String baseUrl = "http://192.168.1.9:3000/api";
  static const String login = "/auth/login";
  static const String logout = "/auth/logout";
  static const String register = "/auth/register";
  static const String forgotPassword = "/auth/forgot-password";
  static const String verifyOtp = "/auth/verify-otp";
  static const String resetPassword = "/auth/reset-password";
  static const String sliders = "sliders";
  static const String bestseller = "products-bestseller";
  static const String wishlist = "wishlist";
  static const String addToWishlist = "add-to-wishlist";
  static const String removeFromWishlist = "remove-from-wishlist";
  static const String cart = "cart";
  static const String addToCart = "add-to-cart";
  static const String removeFromCart = "remove-from-cart";
  static const String updatecart = "update-cart";
  static const String checkout = "checkout";
  static const String governorates = "governorates";
  static const String placeorder = "place-order";
  static const String updateProfile = "update-profile";
  static const String searchDoctors = "/doctors/search";
  static const String popularDoctors = "/analytics/doctors/top";
  static const String doctorDetails = "/doctors/:id";
  static const String doctorAvailabilities = "/availabilities/doctor/:id";
  static const String appointments = "/appointments";
  static const String updateAppointment = "/appointments/:id";
  static const String patientAppointments = "/appointments/patient/:id";
  static const String histories = "/histories";
  static const String updateDoctor = "/auth/doctors/:id";
  static const String patientDetails = "/patients/:id";
  static const String updatePatient = "/patients/:id";
  static const String patientRecords = "/records/patient/:id";
  static const String records = "/records";
  static const String recordById = "/records/:id";

  // Cloudinary
  static const String cloudinaryCloudName = "vtn90x1q";
  static const String cloudinaryUploadPreset = "medical_app";
}
