// The legacy import is deliberate: apps that have not migrated to material_ui
// must still be able to use RoleSelector.
// ignore: deprecated_member_use
import 'package:flutter/material.dart' as legacy;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:permission_policy/permission_policy.dart';

/// In-memory implementation of PermissionStorage for testing
class InMemoryPermissionStorage implements PermissionStorage {
  List<Permission> _permissions = [];
  List<Role> _roles = [];
  List<String> _deviceRoles = [];

  @override
  Future<void> initialize() async {}

  @override
  Future<void> storePermissions(List<Permission> permissions) async {
    _permissions = List.from(permissions);
  }

  @override
  Future<List<Permission>> getPermissions() async {
    return List.from(_permissions);
  }

  @override
  Future<Permission?> getPermission(String id) async {
    return _permissions.where((p) => p.id == id).firstOrNull;
  }

  @override
  Future<void> storeRoles(List<Role> roles) async {
    _roles = List.from(roles);
  }

  @override
  Future<List<Role>> getRoles() async {
    return List.from(_roles);
  }

  @override
  Future<Role?> getRole(String id) async {
    return _roles.where((r) => r.id == id).firstOrNull;
  }

  @override
  Future<void> storeDeviceRoles(List<String> roleIds) async {
    _deviceRoles = List.from(roleIds);
  }

  @override
  Future<List<String>> getDeviceRoles() async {
    return List.from(_deviceRoles);
  }

  @override
  Future<void> clearDeviceRoles() async {
    _deviceRoles = [];
  }

  @override
  Future<void> clear() async {
    _permissions = [];
    _roles = [];
    _deviceRoles = [];
  }
}

void main() {
  final Map<String, Widget Function(Widget)> apps = {
    'material_ui': (child) => MaterialApp(home: Scaffold(body: child)),
    'flutter/material.dart': (child) =>
        legacy.MaterialApp(home: legacy.Scaffold(body: child)),
    'French flutter/material.dart': (child) => legacy.MaterialApp(
      home: legacy.Scaffold(
        body: Builder(
          builder: (context) => Localizations.override(
            context: context,
            locale: const Locale('fr'),
            child: child,
          ),
        ),
      ),
    ),
  };
  const Map<String, RoleSelectorStyle> styles = {
    'list': RoleSelectorStyle.list(),
    'chips': RoleSelectorStyle.chips(),
    'cards': RoleSelectorStyle.cards(),
  };

  setUp(() async {
    PermissionPolicy.reset();
    final policy = PermissionPolicy.createWithStorage(
      InMemoryPermissionStorage(),
    );
    await policy.initialize();
    await policy.configure(
      permissions: [],
      roles: [const Role(id: 'viewer', name: 'Viewer')],
    );
  });

  tearDown(PermissionPolicy.reset);

  for (final app in apps.entries) {
    for (final style in styles.entries) {
      testWidgets('${style.key} style works in a ${app.key} app', (
        tester,
      ) async {
        final List<String> changes = [];
        await tester.pumpWidget(
          app.value(
            RoleSelector(
              style: style.value,
              onRoleChanged: (role, isSelected) =>
                  changes.add('${role.id}:$isSelected'),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        await tester.tap(find.text('Viewer'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(changes, ['viewer:true']);
      });
    }
  }
}
