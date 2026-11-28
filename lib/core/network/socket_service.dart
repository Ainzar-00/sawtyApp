import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;
import '../../features/auth/presentation/providers/auth_notifier.dart';
import '../../features/auth/presentation/providers/auth_state.dart';
import '../../features/polls/domain/entities/poll_results_entity.dart';
import '../config/app_config.dart';
import '../storage/secure_storage_service.dart';
import 'dio_client.dart';
import 'socket_events.dart';

final socketServiceProvider = Provider<SocketService>((ref) {
  final storage = ref.watch(secureStorageServiceProvider);
  final authNotifier = ref.watch(authEventNotifierProvider);
  final serverUrl = ref.watch(serverUrlProvider);

  final service = SocketService(
    storage: storage,
    serverUrl: serverUrl,
    onAccountSuspended: authNotifier.triggerSuspended,
    onAuthFailure: authNotifier.triggerUnauthenticated,
  );

  ref.onDispose(service.dispose);
  return service;
});

final socketConnectionStatusProvider = StreamProvider<SocketConnectionStatus>((ref) async* {
  final service = ref.watch(socketServiceProvider);
  yield service.status;
  yield* service.connectionStatusStream;
});

/// Watches authentication state and keeps the Socket.IO connection synchronized.
final socketLifecycleProvider = Provider<void>((ref) {
  final service = ref.watch(socketServiceProvider);
  final authState = ref.watch(authStateProvider);

  if (authState.isAuthenticated) {
    service.connect();
  } else if (authState.status != AuthStatus.initial &&
      authState.status != AuthStatus.loading) {
    service.disconnect();
  }
});

class SocketService {
  final SecureStorageService _storage;
  final String _serverUrl;
  final VoidCallback? onAccountSuspended;
  final VoidCallback? onAuthFailure;

  io.Socket? _socket;
  SocketConnectionStatus _status = SocketConnectionStatus.disconnected;
  bool _isDisposed = false;
  bool _isConnecting = false;
  bool _isRefreshingToken = false;
  int _refreshRetryCount = 0;

  final Set<String> _joinedPolls = <String>{};
  final Set<String> _joinedPetitions = <String>{};

  final _statusController = StreamController<SocketConnectionStatus>.broadcast();
  final _pollResultsController = StreamController<PollResultsEntity>.broadcast();
  final _pollLifecycleController = StreamController<PollLifecycleEvent>.broadcast();
  final _petitionSignatureController = StreamController<PetitionSignatureEvent>.broadcast();
  final _petitionLifecycleController = StreamController<PetitionLifecycleEvent>.broadcast();
  final _catalogInvalidateController = StreamController<CatalogInvalidateEvent>.broadcast();
  final _groupMembershipRevokedController = StreamController<GroupMembershipRevokedEvent>.broadcast();
  final _notificationController = StreamController<SocketNotificationEvent>.broadcast();
  final _socketErrorController = StreamController<SocketErrorEvent>.broadcast();

  SocketService({
    required SecureStorageService storage,
    required String serverUrl,
    this.onAccountSuspended,
    this.onAuthFailure,
  })  : _storage = storage,
        _serverUrl = serverUrl;

  SocketConnectionStatus get status => _status;
  bool get isConnected => _status == SocketConnectionStatus.connected && (_socket?.connected ?? false);

  Stream<SocketConnectionStatus> get connectionStatusStream => _statusController.stream;
  Stream<PollResultsEntity> get onPollResultsUpdated => _pollResultsController.stream;
  Stream<PollLifecycleEvent> get onPollLifecycle => _pollLifecycleController.stream;
  Stream<PetitionSignatureEvent> get onPetitionSignatureUpdated => _petitionSignatureController.stream;
  Stream<PetitionLifecycleEvent> get onPetitionLifecycle => _petitionLifecycleController.stream;
  Stream<CatalogInvalidateEvent> get onCatalogInvalidate => _catalogInvalidateController.stream;
  Stream<GroupMembershipRevokedEvent> get onGroupMembershipRevoked =>
      _groupMembershipRevokedController.stream;
  Stream<SocketNotificationEvent> get onNotificationNew => _notificationController.stream;
  Stream<SocketErrorEvent> get onSocketError => _socketErrorController.stream;

  void _setStatus(SocketConnectionStatus newStatus) {
    if (_isDisposed || _status == newStatus) return;
    _status = newStatus;
    _statusController.add(newStatus);
  }

  Future<void> connect() async {
    if (_isDisposed || _isConnecting) return;
    if (_socket != null && _socket!.connected) return;

    _isConnecting = true;
    _setStatus(SocketConnectionStatus.connecting);

    try {
      final token = await _storage.getAccessToken();
      if (token == null || token.isEmpty || _isDisposed) {
        _setStatus(SocketConnectionStatus.disconnected);
        return;
      }

      _disposeSocketInstance();

      final options = io.OptionBuilder()
          .setTransports(['websocket'])
          .setAuth({'token': token})
          .disableAutoConnect()
          .enableReconnection()
          .setReconnectionAttempts(5)
          .setReconnectionDelay(1500)
          .setReconnectionDelayMax(5000)
          .build();

      final socket = io.io(_serverUrl, options);
      _socket = socket;
      _registerListeners(socket);
      socket.connect();
    } finally {
      _isConnecting = false;
    }
  }

  void _registerListeners(io.Socket socket) {
    socket.onConnect((_) {
      _refreshRetryCount = 0;
      _setStatus(SocketConnectionStatus.connected);
      _rejoinActiveRooms();
    });

    socket.on('server:ready', (_) {
      _refreshRetryCount = 0;
      _setStatus(SocketConnectionStatus.connected);
      _rejoinActiveRooms();
    });

    socket.onDisconnect((_) {
      _setStatus(SocketConnectionStatus.disconnected);
    });

    socket.onReconnectAttempt((_) {
      _setStatus(SocketConnectionStatus.reconnecting);
    });

    socket.onConnectError((error) {
      _handleConnectError(error);
    });

    socket.on('poll:results_updated', (data) {
      final map = _asMap(data);
      if (map != null) {
        _pollResultsController.add(PollResultsEntity.fromJson(map));
      }
    });

    socket.on('poll:published', (data) {
      final map = _asMap(data);
      if (map != null) {
        _pollLifecycleController.add(PollLifecycleEvent.fromPublishedJson(map));
      }
    });

    socket.on('poll:closed', (data) {
      final map = _asMap(data);
      if (map != null) {
        _pollLifecycleController.add(PollLifecycleEvent.fromClosedJson(map));
      }
    });

    socket.on('petition:signature_updated', (data) {
      final map = _asMap(data);
      if (map != null) {
        _petitionSignatureController.add(PetitionSignatureEvent.fromJson(map));
      }
    });

    socket.on('petition:published', (data) {
      final map = _asMap(data);
      if (map != null) {
        _petitionLifecycleController.add(PetitionLifecycleEvent.fromPublishedJson(map));
      }
    });

    socket.on('petition:closed', (data) {
      final map = _asMap(data);
      if (map != null) {
        _petitionLifecycleController.add(PetitionLifecycleEvent.fromClosedJson(map));
      }
    });

    socket.on('catalog:invalidate', (data) {
      final map = _asMap(data);
      if (map != null) {
        _catalogInvalidateController.add(CatalogInvalidateEvent.fromJson(map));
      }
    });

    socket.on('group:membership_revoked', (data) {
      final map = _asMap(data);
      if (map != null) {
        _groupMembershipRevokedController.add(GroupMembershipRevokedEvent.fromJson(map));
      }
    });

    socket.on('notification:new', (data) {
      final map = _asMap(data);
      if (map != null) {
        _notificationController.add(SocketNotificationEvent.fromJson(map));
      }
    });

    socket.on('socket:error', (data) {
      final map = _asMap(data);
      if (map != null) {
        _socketErrorController.add(SocketErrorEvent.fromJson(map));
      }
    });
  }

  Future<void> _handleConnectError(dynamic error) async {
    final code = extractErrorCode(error);

    if (code == 'ACCOUNT_ACCESS_REVOKED') {
      disconnect();
      onAccountSuspended?.call();
      return;
    }

    if (code == 'ACCESS_TOKEN_EXPIRED' && !_isRefreshingToken && _refreshRetryCount < 2) {
      _isRefreshingToken = true;
      _refreshRetryCount += 1;
      _setStatus(SocketConnectionStatus.reconnecting);

      try {
        final refreshedToken = await _refreshAccessToken();
        if (refreshedToken != null && !_isDisposed) {
          _socket?.auth = {'token': refreshedToken};
          _socket?.connect();
          return;
        }
      } finally {
        _isRefreshingToken = false;
      }

      disconnect();
      onAuthFailure?.call();
      return;
    }

    if (code == 'ACCESS_TOKEN_INVALID' || code == 'ACCESS_TOKEN_REQUIRED') {
      disconnect();
      return;
    }

    _setStatus(SocketConnectionStatus.error);
  }

  Future<String?> _refreshAccessToken() async {
    try {
      final refreshToken = await _storage.getRefreshToken();
      if (refreshToken == null || refreshToken.isEmpty) return null;

      final refreshDio = Dio(
        BaseOptions(
          baseUrl: '$_serverUrl/api/v1',
          connectTimeout: AppConfig.connectTimeout,
          receiveTimeout: AppConfig.receiveTimeout,
          headers: const {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
        ),
      );

      final response = await refreshDio.post(
        '/auth/refresh',
        data: {'refreshToken': refreshToken},
      );

      if (response.statusCode == 200 && response.data is Map<String, dynamic>) {
        final data = response.data['data'] as Map<String, dynamic>?;
        final newAccessToken = data?['accessToken'] as String?;
        final newRefreshToken = data?['refreshToken'] as String? ?? refreshToken;

        if (newAccessToken != null && newAccessToken.isNotEmpty) {
          await _storage.saveTokens(
            accessToken: newAccessToken,
            refreshToken: newRefreshToken,
          );
          return newAccessToken;
        }
      }
    } catch (_) {
      await _storage.clearAll();
    }
    return null;
  }

  @visibleForTesting
  static String? extractErrorCode(dynamic error) {
    if (error is Map) {
      final data = error['data'];
      if (data is Map && data['code'] != null) {
        return data['code'].toString();
      }
      if (error['code'] != null) {
        return error['code'].toString();
      }
    }
    return null;
  }

  static Map<String, dynamic>? _asMap(dynamic data) {
    if (data is Map<String, dynamic>) return data;
    if (data is Map) {
      return data.map((key, value) => MapEntry(key.toString(), value));
    }
    return null;
  }

  void _rejoinActiveRooms() {
    final socket = _socket;
    if (socket == null || !socket.connected) return;

    for (final pollId in _joinedPolls) {
      socket.emit('poll:join', pollId);
    }
    for (final petitionId in _joinedPetitions) {
      socket.emit('petition:join', petitionId);
    }
  }

  void joinPoll(String pollId) {
    if (pollId.isEmpty || _isDisposed) return;
    _joinedPolls.add(pollId);
    if (_socket?.connected ?? false) {
      _socket!.emit('poll:join', pollId);
    }
  }

  void leavePoll(String pollId) {
    if (pollId.isEmpty) return;
    _joinedPolls.remove(pollId);
    if (_socket?.connected ?? false) {
      _socket!.emit('poll:leave', pollId);
    }
  }

  void joinPetition(String petitionId) {
    if (petitionId.isEmpty || _isDisposed) return;
    _joinedPetitions.add(petitionId);
    if (_socket?.connected ?? false) {
      _socket!.emit('petition:join', petitionId);
    }
  }

  void leavePetition(String petitionId) {
    if (petitionId.isEmpty) return;
    _joinedPetitions.remove(petitionId);
    if (_socket?.connected ?? false) {
      _socket!.emit('petition:leave', petitionId);
    }
  }

  void disconnect() {
    _joinedPolls.clear();
    _joinedPetitions.clear();
    _disposeSocketInstance();
    _setStatus(SocketConnectionStatus.disconnected);
  }

  void _disposeSocketInstance() {
    if (_socket != null) {
      _socket!.clearListeners();
      _socket!.disconnect();
      _socket!.dispose();
      _socket = null;
    }
  }

  void dispose() {
    if (_isDisposed) return;
    _isDisposed = true;
    _joinedPolls.clear();
    _joinedPetitions.clear();
    _disposeSocketInstance();

    _statusController.close();
    _pollResultsController.close();
    _pollLifecycleController.close();
    _petitionSignatureController.close();
    _petitionLifecycleController.close();
    _catalogInvalidateController.close();
    _groupMembershipRevokedController.close();
    _notificationController.close();
    _socketErrorController.close();
  }
}
