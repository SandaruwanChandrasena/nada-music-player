import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../library/presentation/bloc/library_bloc.dart';
import '../../library/presentation/bloc/library_event.dart';
import 'permission_screen.dart';

enum _Access { checking, allowed, denied }

// Checks the music permission when the app opens.
// Allowed -> shows [child]. Not allowed -> shows the Nada screen first.
// The Android box shows only after the user taps "Allow" there.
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
    _check();
  }

  // Only looks. No Android box here.
  Future<void> _check() async {
    final allowed =
        await Permission.audio.isGranted || await Permission.storage.isGranted;
    if (!mounted) return;
    if (allowed) {
      await _open();
    } else {
      setState(() => _access = _Access.denied);
    }
  }

  // Runs when the user taps "Allow" on the Nada screen.
  Future<void> _ask() async {
    // Android 13+ uses "audio". Android 12 and below uses "storage".
    var result = await Permission.audio.request();
    if (!result.isGranted) {
      result = await Permission.storage.request();
    }
    if (!mounted) return;
    if (result.isGranted) await _open();
  }

  Future<void> _open() async {
    // Android 13+ needs this to show the music notification.
    // We do not wait for a yes. Music plays even if the answer is no.
    // Android 12 and below: no dialog, it is allowed already.
    await Permission.notification.request();
    if (!mounted) return;
    context.read<LibraryBloc>().add(const LibraryLoadRequested());
    setState(() => _access = _Access.allowed);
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