/** The vendor fields the vendor app is allowed to see. */
export function publicVendor(v) {
  return {
    id: v.id,
    phone: v.phone,
    phoneNumber: v.phone ? `+91${v.phone}` : null,
    email: v.email,
    name: v.full_name,
    businessName: v.business_name,
    vendorType: v.vendor_type,
    gstNumber: v.gst_number,
    licenceNumber: v.licence_number,
    aadhaarLast4: v.aadhaar_last4,
    address: v.address_line
      ? { addressLine: v.address_line, city: v.city, state: v.state, pincode: v.pincode }
      : null,
    status: v.status,
    hasPassword: Boolean(v.password_hash),
    emailVerified: Boolean(v.email && v.email_verified_at),
    createdAt: v.created_at,
  };
}
