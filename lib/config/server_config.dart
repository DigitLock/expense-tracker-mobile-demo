import 'package:shared_preferences/shared_preferences.dart';

class ServerConfig {
  String host;
  int grpcPort;
  int restPort;

  ServerConfig({
    this.host = '46.224.29.194',
    this.grpcPort = 50051,
    this.restPort = 8081,
  });

  String get grpcAddress => '$host:$grpcPort';
  String get restBaseUrl => 'http://$host:$restPort';

  Future<void> save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('server_host', host);
    await prefs.setInt('grpc_port', grpcPort);
    await prefs.setInt('rest_port', restPort);
  }

  static Future<ServerConfig> load() async {
    final prefs = await SharedPreferences.getInstance();
    return ServerConfig(
      host: prefs.getString('server_host') ?? '46.224.29.194',
      grpcPort: prefs.getInt('grpc_port') ?? 50051,
      restPort: prefs.getInt('rest_port') ?? 8081,
    );
  }
}
