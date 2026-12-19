import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../library/presentation/bloc/library_bloc.dart';
import '../../library/presentation/bloc/library_event.dart';
import 'permission_screen.dart';

enum _Access { checking, allowed, denied }

// Asks for music permission when the app opens.
// Allowed -> shows [child]. Not allowed -> shows the explain screen.
class PermissionGate extends StatefulWidget {
  const PermissionGate({super.key, required this.child});

  final Widget child;

  @override
  State<PermissionGate> createState() => _PermissionGateState();
}

class _PermissionGateState extends State<PermissionGate> {
  _Access _access = _Access.checking;

  @override
  void initState() {
    super.initState();
    _ask();
  }

  Future<void> _ask() async {
    // Android 13+ uses "audio". Android 12 and below uses "storage".
    // If it is already allowed, no dialog shows.
    var result = await Permission.audio.request();
    if (!result.isGranted) {
      result = await Permission.storage.request();
    }
    if (!mounted) return;
    if (result.isGranted) {
      // Android 13+ needs this to show the music notification.
      // We do not wait for a yes. Music plays even if the answer is no.
      // Android 12 and below: no dialog, it is allowed already.
      await Permission.notification.request();
      if (!mounted) return;
      context.read<LibraryBloc>().add(const LibraryLoadRequested());
      setState(() => _access = _Access.allowed);
    } else {
      setState(() => _access = _Access.denied);
    }
  }

  @override
  Widget build(BuildContext context) {
    switch (_access) {
      case _Access.checking:
        return const Scaffold(
          body: Center(child: CircularProgressIndicator()),
        );
      case _Access.allowed:
        return widget.child;
      case _Access.denied:
        return PermissionScreen(
          onAllow: _ask,
          onOpenSettings: openAppSettings,
        );
    }
  }
}