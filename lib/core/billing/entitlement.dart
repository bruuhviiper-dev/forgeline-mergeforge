sealed class Entitlement {
  const Entitlement();
}

class EntitlementFree extends Entitlement {
  const EntitlementFree();
}

class EntitlementPro extends Entitlement {
  final String source; // 'subscription' | 'lifetime' | 'restored'
  final DateTime? expiresAt;
  const EntitlementPro({required this.source, this.expiresAt});
}
