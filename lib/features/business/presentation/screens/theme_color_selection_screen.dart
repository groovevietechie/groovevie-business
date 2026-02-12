import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ionicons/ionicons.dart';
import 'package:groovevie_business/features/business/providers/business_provider.dart';

class ThemeColorSelectionScreen extends ConsumerStatefulWidget {
  const ThemeColorSelectionScreen({super.key});

  @override
  ConsumerState<ThemeColorSelectionScreen> createState() => _ThemeColorSelectionScreenState();
}

class _ThemeColorSelectionScreenState extends ConsumerState<ThemeColorSelectionScreen> {
  String _selectedColor = '#000000';
  bool _isLoading = false;

  // Predefined color palette
  final List<ColorOption> _colors = [
    ColorOption(name: 'Black', hex: '#000000'),
    ColorOption(name: 'Red', hex: '#EF4444'),
    ColorOption(name: 'Orange', hex: '#F97316'),
    ColorOption(name: 'Amber', hex: '#F59E0B'),
    ColorOption(name: 'Yellow', hex: '#EAB308'),
    ColorOption(name: 'Lime', hex: '#84CC16'),
    ColorOption(name: 'Green', hex: '#22C55E'),
    ColorOption(name: 'Emerald', hex: '#10B981'),
    ColorOption(name: 'Teal', hex: '#14B8A6'),
    ColorOption(name: 'Cyan', hex: '#06B6D4'),
    ColorOption(name: 'Sky', hex: '#0EA5E9'),
    ColorOption(name: 'Blue', hex: '#3B82F6'),
    ColorOption(name: 'Indigo', hex: '#6366F1'),
    ColorOption(name: 'Violet', hex: '#8B5CF6'),
    ColorOption(name: 'Purple', hex: '#A855F7'),
    ColorOption(name: 'Fuchsia', hex: '#D946EF'),
    ColorOption(name: 'Pink', hex: '#EC4899'),
    ColorOption(name: 'Rose', hex: '#F43F5E'),
    ColorOption(name: 'Slate', hex: '#64748B'),
    ColorOption(name: 'Gray', hex: '#6B7280'),
  ];

  Future<void> _handleSave() async {
    setState(() => _isLoading = true);

    try {
      await ref.read(businessProvider.notifier).updateBusiness(
        themeColorHex: _selectedColor,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Theme color saved!')),
        );
        context.go('/dashboard');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Color _hexToColor(String hex) {
    final hexCode = hex.replaceAll('#', '');
    return Color(int.parse('FF$hexCode', radix: 16));
  }

  @override
  Widget build(BuildContext context) {
    final business = ref.watch(businessProvider).value;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Choose Theme Color'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Icon(Ionicons.color_palette, size: 64, color: Colors.black26),
                    const SizedBox(height: 16),
                    Text(
                      'Welcome, ${business?.name ?? 'Business'}!',
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Choose a theme color for your menu in the Groove app',
                      style: TextStyle(fontSize: 16, color: Colors.black54),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 32),

                    // Preview Card
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: _hexToColor(_selectedColor),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Text(
                            business?.name ?? 'Your Business',
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Menu Preview',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.white70,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),

                    // Color Grid
                    const Text(
                      'Select a color:',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 16),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 4,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                      ),
                      itemCount: _colors.length,
                      itemBuilder: (context, index) {
                        final colorOption = _colors[index];
                        final isSelected = _selectedColor == colorOption.hex;

                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              _selectedColor = colorOption.hex;
                            });
                          },
                          child: Column(
                            children: [
                              Container(
                                width: 60,
                                height: 60,
                                decoration: BoxDecoration(
                                  color: _hexToColor(colorOption.hex),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: isSelected ? Colors.black : Colors.black12,
                                    width: isSelected ? 3 : 1,
                                  ),
                                ),
                                child: isSelected
                                    ? const Icon(
                                        Ionicons.checkmark,
                                        color: Colors.white,
                                        size: 32,
                                      )
                                    : null,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                colorOption.name,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),

            // Bottom Button
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ElevatedButton(
                    onPressed: _isLoading ? null : _handleSave,
                    child: _isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Save & Continue'),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: _isLoading
                        ? null
                        : () {
                            context.go('/dashboard');
                          },
                    child: const Text('Skip for now'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ColorOption {
  final String name;
  final String hex;

  ColorOption({required this.name, required this.hex});
}
