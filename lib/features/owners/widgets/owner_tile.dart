import 'package:flutter/material.dart';

import '../../../data/models/owner.dart';
import '../../../shared/widgets/list_row.dart';

/// One row of the owner list, a `ListRow`: a person in the circle, the
/// name and, if known, a contact on a muted line.
class OwnerTile extends StatelessWidget {
  /// Creates the row for [owner], calling [onTap] when tapped.
  const OwnerTile({super.key, required this.owner, required this.onTap});

  /// The owner shown.
  final Owner owner;

  /// Opens the owner detail.
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListRow(
      leading: const Icon(Icons.person),
      title: owner.fullName,
      thirdLine: owner.phone ?? owner.email,
      onTap: onTap,
    );
  }
}
