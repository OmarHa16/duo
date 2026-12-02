/// Default values used when Firebase Remote Config cannot be fetched.
///
/// Keys match the Remote Config keys in the spec (section 6).
/// `promo_start_epoch` of 0 means "no promo window" until a real start time
/// is published.
const Map<String, Object> remoteConfigDefaults = {
  'promo_start_epoch': 0,
  'promo_duration_days': 30,
  'min_app_version': '1.0.0',
  'force_update': false,
};
