abstract class NetworkInfo {
  Future<bool> get isConnected;
}

// À remplacer par une vraie vérification (connectivity_plus).
class AlwaysConnected implements NetworkInfo {
  @override
  Future<bool> get isConnected async => true;
}
