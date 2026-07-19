import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/theme/app_theme.dart';
import '../../../domain/models/expense.dart';
import '../../../domain/models/expense_category.dart';
import '../../../shared/widgets/primary_button.dart';
import 'package:expense_tracker/features/expense_form/controller/expense_form_controller.dart';
import 'package:expense_tracker/core/utils/build_context_extensions.dart';
import '../../../data/repositories/expense_repository_impl.dart';
import '../../../data/remote/gemini_service.dart';
import '../../../shared/widgets/analyzing_loader.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ExpenseFormScreen extends ConsumerStatefulWidget {
  final String? expenseId;
  final bool startScan;
  final bool directToCamera;

  const ExpenseFormScreen({
    super.key,
    this.expenseId,
    this.startScan = false,
    this.directToCamera = false,
  });

  @override
  ConsumerState<ExpenseFormScreen> createState() => _ExpenseFormScreenState();
}

class _ExpenseFormScreenState extends ConsumerState<ExpenseFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _merchantController;
  late TextEditingController _amountController;
  late TextEditingController _noteController;
  ExpenseCategory _selectedCategory = ExpenseCategory.food;
  DateTime _selectedDate = DateTime.now();

  Expense? _existingExpense;
  bool _isScanning = false;

  @override
  void initState() {
    super.initState();
    _merchantController = TextEditingController();
    _amountController = TextEditingController();
    _noteController = TextEditingController();

    if (widget.expenseId != null) {
      // Load existing expense
      Future.microtask(() async {
        final expense = await ref
            .read(expenseRepositoryProvider)
            .getExpenseById(widget.expenseId!);
        if (expense != null && mounted) {
          setState(() {
            _existingExpense = expense;
            _merchantController.text = expense.merchantName;
            _amountController.text = expense.amount.toString();
            _noteController.text = expense.note ?? '';
            _selectedDate = expense.date;
            _selectedCategory = expense.category;
          });
        }
      });
    } else if (widget.startScan) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scanReceipt(directToCamera: widget.directToCamera);
      });
    }
  }

  @override
  void dispose() {
    _merchantController.dispose();
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _scanReceipt({bool directToCamera = false}) async {
    final ImageSource? source = directToCamera ? ImageSource.camera : await showModalBottomSheet<ImageSource>(
      context: context,
      useRootNavigator: true,
      backgroundColor: AppTheme.cardColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(
                LucideIcons.camera,
                color: AppTheme.primaryNeon,
              ),
              title: Text(
                'Take a photo',
                style: TextStyle(color: AppTheme.textPrimary),
              ),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
            ListTile(
              leading: Icon(
                LucideIcons.image,
                color: AppTheme.primaryNeon,
              ),
              title: Text(
                'Choose from gallery',
                style: TextStyle(color: AppTheme.textPrimary),
              ),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );

    if (source == null) return;

    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(
      source: source,
      imageQuality: 50, // Compress image to reduce size
      maxWidth: 1080, // Limit dimensions to save bandwidth
    );

    if (image == null) return;

    setState(() {
      _isScanning = true;
    });

    try {
      final bytes = await image.readAsBytes();
      final gemini = GeminiService();
      // Use simple mime mapping or hardcode for now
      final scannedData = await gemini.scanReceipt(bytes, 'image/jpeg');

      // Check if it's actually a receipt by validating if any critical data was found
      if (scannedData.amount == null && scannedData.merchantName == null && scannedData.date == null) {
        throw Exception('Could not extract receipt details. Please ensure the image is a valid receipt or bill.');
      }

      setState(() {
        if (scannedData.merchantName != null) {
          _merchantController.text = scannedData.merchantName!;
        }
        if (scannedData.amount != null) {
          _amountController.text = scannedData.amount!.toString();
        }
        if (scannedData.date != null) {
          _selectedDate = scannedData.date!;
        }
        if (scannedData.category != null) {
          _selectedCategory = scannedData.category!;
        }
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Receipt parsed successfully. Please review.'),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Scanning failed: $e')));
      }
    } finally {
      if (mounted) {
        setState(() {
          _isScanning = false;
        });
      }
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  void _saveForm() async {
    if (!_formKey.currentState!.validate()) return;

    final amount = double.tryParse(_amountController.text) ?? 0.0;
    
    // Combine selected date with current time so newly added expenses appear at the top of the day
    final now = DateTime.now();
    final finalDate = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      _existingExpense?.date.hour ?? now.hour,
      _existingExpense?.date.minute ?? now.minute,
      _existingExpense?.date.second ?? now.second,
    );

    final expense =
        _existingExpense?.copyWith(
          merchantName: _merchantController.text,
          amount: amount,
          date: finalDate,
          category: _selectedCategory,
          note: _noteController.text,
        ) ??
        Expense(
          merchantName: _merchantController.text,
          amount: amount,
          date: finalDate,
          category: _selectedCategory,
          note: _noteController.text,
        );

    final controller = ref.read(
      expenseFormControllerProvider(widget.expenseId).notifier,
    );
    await controller.saveExpense(expense, isEditing: _existingExpense != null);

    if (mounted) {
      context.go('/');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.expenseId != null;
    final state = ref.watch(expenseFormControllerProvider(widget.expenseId));

    return Scaffold(
      backgroundColor: AppTheme.darkBackground,
      appBar: AppBar(
        title: Text(
          isEditing ? 'Edit Expense' : 'Add Expense',
          style: TextStyle(
            color: AppTheme.textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(LucideIcons.arrow_left, color: AppTheme.textPrimary),
          onPressed: () => context.pop(),
        ),
        actions: [
          if (!isEditing)
            IconButton(
              icon: Icon(
                LucideIcons.scan_line,
                color: AppTheme.primaryNeon,
              ),
              onPressed: _scanReceipt,
            ),
        ],
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, 12, 20, context.bottomNavPadding() + 120),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _amountController,
                keyboardType: TextInputType.numberWithOptions(
                  decimal: true,
                ),
                style: Theme.of(context).textTheme.displayMedium?.copyWith(
                  color: AppTheme.primaryNeon,
                ),
                decoration: const InputDecoration(
                  prefixText: '₹ ',
                  labelText: 'Amount',
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Enter amount';
                  if (double.tryParse(value) == null) return 'Invalid number';
                  return null;
                },
              ),
              SizedBox(height: 24.h),
              TextFormField(
                controller: _merchantController,
                decoration: const InputDecoration(
                  labelText: 'Merchant Name',
                  prefixIcon: Icon(LucideIcons.store),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty)
                    return 'Enter merchant name';
                  return null;
                },
              ),
              SizedBox(height: 24.h),
              // Category Picker
              Text('Category', style: Theme.of(context).textTheme.titleMedium),
              SizedBox(height: 12.h),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: ExpenseCategory.values.map((cat) {
                  final isSelected = _selectedCategory == cat;
                  return ChoiceChip(
                    label: Text(cat.label),
                    selected: isSelected,
                    onSelected: (selected) {
                      if (selected) {
                        setState(() => _selectedCategory = cat);
                      }
                    },
                    selectedColor: cat.color.withValues(alpha: 0.2),
                    backgroundColor: AppTheme.cardColor,
                    labelStyle: TextStyle(
                      color: isSelected ? cat.color : AppTheme.textSecondary,
                      fontWeight: isSelected
                          ? FontWeight.bold
                          : FontWeight.normal,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16.r),
                      side: BorderSide(
                        color: isSelected ? cat.color : AppTheme.darkBackground,
                      ),
                    ),
                  );
                }).toList(),
              ),
              SizedBox(height: 24.h),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('Date'),
                subtitle: Text('${_selectedDate.toLocal()}'.split(' ')[0]),
                trailing: Icon(LucideIcons.calendar),
                onTap: () => _selectDate(context),
              ),
              SizedBox(height: 24.h),
              TextFormField(
                controller: _noteController,
                decoration: const InputDecoration(
                  labelText: 'Note (Optional)',
                  prefixIcon: Icon(Icons.format_align_left),
                ),
              ),
              SizedBox(height: 40.h),
              PrimaryButton(
                text: 'Save Expense',
                isLoading: state is AsyncLoading,
                onPressed: _saveForm,
              ),
              SizedBox(height: 40.h),
            ],
          ),
        ),
      ),
          if (_isScanning)
            Container(
              color: AppTheme.darkBackground.withValues(alpha: 0.9),
              child: const TrendingAnalyzingLoader(),
            ),
        ],
      ),
    );
  }
}
