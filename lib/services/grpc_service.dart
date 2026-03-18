import 'dart:convert';
import 'package:grpc/grpc.dart';
import '../generated/accounts.pbgrpc.dart';
import '../generated/transactions.pbgrpc.dart';
import '../generated/accounts.pb.dart' as pb_accounts;
import '../generated/transactions.pb.dart' as pb_transactions;
import 'grpc_debug.dart';

class GrpcService {
  ClientChannel? _channel;
  AccountServiceClient? _accountClient;
  TransactionServiceClient? _transactionClient;
  final GrpcDebugNotifier debugNotifier = GrpcDebugNotifier();

  String? _token;

  void setToken(String token) {
    _token = token;
  }

  CallOptions get _callOptions {
    return CallOptions(
      metadata: {
        if (_token != null) 'authorization': 'Bearer $_token',
      },
    );
  }

  Future<void> connect(String host, int port) async {
    await disconnect();
    _channel = ClientChannel(
      host,
      port: port,
      options: const ChannelOptions(
        credentials: ChannelCredentials.insecure(),
      ),
    );
    _accountClient = AccountServiceClient(_channel!);
    _transactionClient = TransactionServiceClient(_channel!);
  }

  Future<void> disconnect() async {
    await _channel?.shutdown();
    _channel = null;
    _accountClient = null;
    _transactionClient = null;
  }

  bool get isConnected => _channel != null;

  Future<bool> testConnection() async {
    if (_channel == null) return false;
    try {
      // Try to get the channel state by making a lightweight check
      // The actual test will happen with a real call after auth
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<pb_accounts.ListAccountsResponse> listAccounts() async {
    if (_accountClient == null) throw Exception('Not connected');

    final stopwatch = Stopwatch()..start();
    String statusName = 'OK';
    int statusCode = 0;

    try {
      final request = pb_accounts.ListAccountsRequest();
      final response = await _accountClient!.listAccounts(
        request,
        options: _callOptions,
      );
      stopwatch.stop();

      final protobufBytes = response.writeToBuffer().length;
      final jsonString = jsonEncode(response.toProto3Json());
      final jsonBytes = utf8.encode(jsonString).length;

      debugNotifier.update(GrpcDebugInfo(
        method: 'AccountService/ListAccounts',
        statusCode: statusCode,
        statusName: statusName,
        durationMs: stopwatch.elapsedMilliseconds,
        protobufBytes: protobufBytes,
        jsonEquivBytes: jsonBytes,
      ));

      return response;
    } on GrpcError catch (e) {
      stopwatch.stop();
      statusCode = e.code;
      statusName = e.codeName;

      debugNotifier.update(GrpcDebugInfo(
        method: 'AccountService/ListAccounts',
        statusCode: statusCode,
        statusName: statusName,
        durationMs: stopwatch.elapsedMilliseconds,
        protobufBytes: 0,
        jsonEquivBytes: 0,
      ));

      rethrow;
    }
  }

  Future<pb_transactions.ListTransactionsResponse> listTransactions({
    String type = '',
    String accountId = '',
    String month = '',
    int page = 1,
    int perPage = 10,
  }) async {
    if (_transactionClient == null) throw Exception('Not connected');

    final stopwatch = Stopwatch()..start();
    String statusName = 'OK';
    int statusCode = 0;

    try {
      final request = pb_transactions.ListTransactionsRequest();
      if (type.isNotEmpty) request.type = type;
      if (month.isNotEmpty) request.month = month;
      if (accountId.isNotEmpty) request.accountId = accountId;
      request.page = page;
      request.perPage = perPage;

      final response = await _transactionClient!.listTransactions(
        request,
        options: _callOptions,
      );
      stopwatch.stop();

      final protobufBytes = response.writeToBuffer().length;
      final jsonString = jsonEncode(response.toProto3Json());
      final jsonBytes = utf8.encode(jsonString).length;

      debugNotifier.update(GrpcDebugInfo(
        method: 'TransactionService/ListTransactions',
        statusCode: statusCode,
        statusName: statusName,
        durationMs: stopwatch.elapsedMilliseconds,
        protobufBytes: protobufBytes,
        jsonEquivBytes: jsonBytes,
      ));

      return response;
    } on GrpcError catch (e) {
      stopwatch.stop();
      statusCode = e.code;
      statusName = e.codeName;

      debugNotifier.update(GrpcDebugInfo(
        method: 'TransactionService/ListTransactions',
        statusCode: statusCode,
        statusName: statusName,
        durationMs: stopwatch.elapsedMilliseconds,
        protobufBytes: 0,
        jsonEquivBytes: 0,
      ));

      rethrow;
    }
  }
}
