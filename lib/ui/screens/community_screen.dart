import 'package:material_ui/material_ui.dart';

import '../components/gradient_scaffold.dart';
import '../components/main_scaffold_with_tabs.dart';

/// Empty Community tab — same scaffold/theme as other tabs; no placeholders.
class CommunityScreen extends StatelessWidget {
  const CommunityScreen({super.key, this.contentOnly = false});

  final bool contentOnly;

  @override
  Widget build(BuildContext context) {
    const body = Column(
      children: [
        ScreenHeader(title: 'Community'),
        Expanded(child: SizedBox.shrink()),
      ],
    );

    if (contentOnly) return body;
    return const GradientScaffold(body: body);
  }
}
