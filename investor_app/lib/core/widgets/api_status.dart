import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/app_colors.dart';
import '../api/api_client.dart';

class InvestorLoader extends StatelessWidget {
  const InvestorLoader({super.key});

  @override
  Widget build(BuildContext context) => Semantics(
        label: 'তথ্য লোড হচ্ছে',
        liveRegion: true,
        child: ExcludeSemantics(
          child: Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              gradient: AppColors.glassGradient,
              border: Border.all(color: AppColors.glassEdge),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Stack(
              alignment: Alignment.center,
              children: [
                SizedBox.square(
                  dimension: 36,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.primary,
                    backgroundColor: AppColors.softGreen,
                  ),
                ),
                Icon(Icons.trending_up_rounded, size: 19, color: AppColors.primary),
              ],
            ),
          ),
        ),
      );
}

class ApiStatus extends StatelessWidget {
  const ApiStatus(this.value, {super.key, required this.onRetry});

  final AsyncValue<Object?> value;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    if (value.isLoading) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [InvestorLoader(), SizedBox(height: 12), Text('তথ্য লোড হচ্ছে…')],
        ),
      );
    }
    final error = value.error;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.sync_problem_rounded, size: 30, color: AppColors.primary),
            const SizedBox(height: 10),
            Text(error is ApiException ? error.message : 'তথ্য লোড করা যায়নি।', textAlign: TextAlign.center),
            const SizedBox(height: 14),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('আবার চেষ্টা করুন'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Shows the branded loader when the user pulls down to refetch data.
class InvestorRefresh extends StatefulWidget {
  const InvestorRefresh({super.key, required this.onRefresh, required this.child});

  final Future<void> Function() onRefresh;
  final Widget child;

  @override
  State<InvestorRefresh> createState() => _InvestorRefreshState();
}

class _InvestorRefreshState extends State<InvestorRefresh> {
  bool _loading = false;

  Future<void> _refresh() async {
    if (_loading) return;
    setState(() => _loading = true);
    try {
      await widget.onRefresh();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(
          const SnackBar(content: Text('তথ্য আপডেট হয়নি। আবার চেষ্টা করুন।')),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        RefreshIndicator.noSpinner(
          onRefresh: _refresh,
          child: ScrollConfiguration(
            behavior: ScrollConfiguration.of(context).copyWith(
              physics: const ClampingScrollPhysics(),
              overscroll: false,
            ),
            child: widget.child,
          ),
        ),
        if (_loading)
          Positioned(
            top: MediaQuery.paddingOf(context).top + 12,
            left: 0,
            right: 0,
            child: const IgnorePointer(child: Center(child: InvestorLoader())),
          ),
      ],
    );
  }
}
