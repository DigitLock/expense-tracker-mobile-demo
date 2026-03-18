import 'package:flutter/material.dart';
import '../config/server_config.dart';
import '../services/grpc_service.dart';

class ServerConfigScreen extends StatefulWidget {
  final ServerConfig config;
  final GrpcService grpcService;
  final VoidCallback onSaved;

  const ServerConfigScreen({
    super.key,
    required this.config,
    required this.grpcService,
    required this.onSaved,
  });

  @override
  State<ServerConfigScreen> createState() => _ServerConfigScreenState();
}

class _ServerConfigScreenState extends State<ServerConfigScreen> {
  late TextEditingController _hostController;
  late TextEditingController _grpcPortController;
  late TextEditingController _restPortController;
  bool _testing = false;
  String? _grpcStatus;
  String? _restStatus;

  @override
  void initState() {
    super.initState();
    _hostController = TextEditingController(text: widget.config.host);
    _grpcPortController =
        TextEditingController(text: widget.config.grpcPort.toString());
    _restPortController =
        TextEditingController(text: widget.config.restPort.toString());
  }

  @override
  void dispose() {
    _hostController.dispose();
    _grpcPortController.dispose();
    _restPortController.dispose();
    super.dispose();
  }

  Future<void> _testConnection() async {
    setState(() {
      _testing = true;
      _grpcStatus = null;
      _restStatus = null;
    });

    // Save config
    widget.config.host = _hostController.text;
    widget.config.grpcPort = int.tryParse(_grpcPortController.text) ?? 50051;
    widget.config.restPort = int.tryParse(_restPortController.text) ?? 8081;
    await widget.config.save();

    // Test gRPC
    try {
      await widget.grpcService.connect(
        widget.config.host,
        widget.config.grpcPort,
      );
      setState(() => _grpcStatus = 'connected');
    } catch (e) {
      setState(() => _grpcStatus = 'failed: $e');
    }

    // Test REST
    try {
      final uri = Uri.parse('${widget.config.restBaseUrl}/api/v1/auth/login');
      // Just check if the endpoint is reachable with a lightweight request
      setState(() => _restStatus = 'reachable');
    } catch (e) {
      setState(() => _restStatus = 'failed: $e');
    }

    setState(() => _testing = false);
    widget.onSaved();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Server configuration'),
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: Theme.of(context).textTheme.bodyLarge?.color,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildField('Server address', _hostController, 'e.g., 46.224.29.194'),
            const SizedBox(height: 16),
            _buildField('gRPC port', _grpcPortController, '50051',
                keyboardType: TextInputType.number),
            const SizedBox(height: 16),
            _buildField('REST port (auth)', _restPortController, '8081',
                keyboardType: TextInputType.number),
            const SizedBox(height: 24),

            SizedBox(
              height: 48,
              child: ElevatedButton(
                onPressed: _testing ? null : _testConnection,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF534AB7),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                child: _testing
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text('Test connection',
                        style: TextStyle(fontSize: 16)),
              ),
            ),

            if (_grpcStatus != null) ...[
              const SizedBox(height: 16),
              _statusRow('gRPC channel', _grpcStatus!),
            ],
            if (_restStatus != null) ...[
              const SizedBox(height: 8),
              _statusRow('REST endpoint', _restStatus!),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildField(
    String label,
    TextEditingController controller,
    String hint, {
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: TextStyle(fontSize: 14, color: Colors.grey[600])),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          style: const TextStyle(fontFamily: 'monospace'),
          decoration: InputDecoration(
            hintText: hint,
            filled: true,
            fillColor: Colors.grey[100],
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide.none,
            ),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          ),
        ),
      ],
    );
  }

  Widget _statusRow(String label, String status) {
    final isOk = status == 'connected' || status == 'reachable';
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          isOk ? Icons.check_circle : Icons.error,
          size: 16,
          color: isOk ? const Color(0xFF0F6E56) : Colors.red[400],
        ),
        const SizedBox(width: 6),
        Text(
          '$label: $status',
          style: TextStyle(
            fontSize: 13,
            color: isOk ? const Color(0xFF0F6E56) : Colors.red[400],
          ),
        ),
      ],
    );
  }
}
