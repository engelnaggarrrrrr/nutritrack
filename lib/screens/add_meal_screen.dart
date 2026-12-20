import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../models/food_item.dart';
import '../providers/nutrition_provider.dart';

class AddMealScreen extends StatefulWidget {
  final FoodItem? initialFood;

  const AddMealScreen({super.key, this.initialFood});

  @override
  State<AddMealScreen> createState() => _AddMealScreenState();
}

class _AddMealScreenState extends State<AddMealScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _caloriesController = TextEditingController();
  final _proteinController = TextEditingController();
  final _carbsController = TextEditingController();
  final _fatController = TextEditingController();
  final _gramsController = TextEditingController(text: '100');

  String _mealType = 'Breakfast';
  File? _pickedImage;

  final List<String> _mealTypes = ['Breakfast', 'Lunch', 'Dinner', 'Snack'];

  @override
  void initState() {
    super.initState();
    final food = widget.initialFood;
    if (food != null) {
      _nameController.text = food.name;
      _applyGrams(100);
    }
  }

  void _applyGrams(double grams) {
    final food = widget.initialFood;
    if (food == null) return;
    final factor = grams / 100.0;
    _caloriesController.text = (food.caloriesPer100g * factor).round().toString();
    _proteinController.text = (food.proteinPer100g * factor).toStringAsFixed(1);
    _carbsController.text = (food.carbsPer100g * factor).toStringAsFixed(1);
    _fatController.text = (food.fatPer100g * factor).toStringAsFixed(1);
  }

  Future<void> _pickPhoto() async {
    final picker = ImagePicker();
    final xFile = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 75,
    );
    if (xFile != null) {
      setState(() {
        _pickedImage = File(xFile.path);
      });
    }
  }

  Future<void> _saveMeal() async {
    if (!_formKey.currentState!.validate()) return;
    final nutrition = context.read<NutritionProvider>();

    try {
      await nutrition.addMeal(
        name: _nameController.text,
        calories: int.parse(_caloriesController.text.trim()),
        protein: double.tryParse(_proteinController.text.trim()) ?? 0,
        carbs: double.tryParse(_carbsController.text.trim()) ?? 0,
        fat: double.tryParse(_fatController.text.trim()) ?? 0,
        mealType: _mealType,
        photoFile: _pickedImage,
        existingImageUrl: widget.initialFood?.imageUrl,
      );
      if (mounted) {
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not save meal: $e')),
        );
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _caloriesController.dispose();
    _proteinController.dispose();
    _carbsController.dispose();
    _fatController.dispose();
    _gramsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isSaving = context.watch<NutritionProvider>().isSaving;

    return Scaffold(
      appBar: AppBar(title: const Text('Log Meal')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Meal / Food Name',
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Enter a meal name' : null,
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                initialValue: _mealType,
                decoration: const InputDecoration(
                  labelText: 'Meal Type',
                  border: OutlineInputBorder(),
                ),
                items: _mealTypes
                    .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                    .toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _mealType = val);
                },
              ),
              if (widget.initialFood != null) ...[
                const SizedBox(height: 14),
                TextFormField(
                  controller: _gramsController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Serving Size (grams)',
                    border: OutlineInputBorder(),
                    helperText: 'Adjust grams to recalculate nutrition values',
                  ),
                  onChanged: (val) {
                    final grams = double.tryParse(val);
                    if (grams != null && grams > 0) {
                      _applyGrams(grams);
                    }
                  },
                ),
              ],
              const SizedBox(height: 14),
              TextFormField(
                controller: _caloriesController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Calories (kcal)',
                  border: OutlineInputBorder(),
                ),
                validator: (v) {
                  final val = int.tryParse(v ?? '');
                  if (val == null || val < 0) return 'Enter valid calories';
                  return null;
                },
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _proteinController,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Protein (g)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      controller: _carbsController,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Carbs (g)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      controller: _fatController,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Fat (g)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: _pickPhoto,
                icon: const Icon(Icons.photo_camera_outlined),
                label: Text(
                  _pickedImage == null
                      ? 'Add Meal Photo (Optional)'
                      : 'Change Meal Photo',
                ),
              ),
              if (_pickedImage != null) ...[
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.file(
                    _pickedImage!,
                    height: 160,
                    fit: BoxFit.cover,
                  ),
                ),
              ],
              const SizedBox(height: 22),
              FilledButton(
                onPressed: isSaving ? null : _saveMeal,
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: isSaving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text('Save Meal'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
