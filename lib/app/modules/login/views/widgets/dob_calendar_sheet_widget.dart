import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../data/config/app_typography.dart';
import '../../../../data/config/appcolor.dart';
import '../../controllers/login_controller.dart';

class DobCalendarSheetWidget extends GetView<LoginController> {
  const DobCalendarSheetWidget({super.key});

  static const List<String> _months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  static const List<String> _shortMonths = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  static const List<String> _weekdays = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  @override
  Widget build(BuildContext context) {
    return Material(
      type: MaterialType.transparency,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.warmIvory,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.16),
              blurRadius: 24.r,
              offset: const Offset(0, -6),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
            children: [
              // Premium Forest Charcoal Header
              _buildHeader(),

              Padding(
                padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 16.h),
                child: Obx(() {
                  if (controller.isYearPickerOpen.value) {
                    return _buildYearGrid();
                  }
                  return _buildMonthCalendar();
                }),
              ),

              // Bottom Actions
              Padding(
                padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 16.h),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          minimumSize: Size(0, 48.h),
                          side: BorderSide(color: AppColors.warmBeige, width: 1.2.w),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14.r),
                          ),
                          backgroundColor: AppColors.softWhite,
                        ),
                        onPressed: () => Get.back(),
                        child: Text(
                          'Cancel'.tr,
                          style: TextStyle(
                            fontSize: 13.5.sp,
                            fontWeight: FontWeight.w700,
                            color: AppColors.softSlate,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      flex: 2,
                      child: InkWell(
                        onTap: controller.confirmDobSelection,
                        borderRadius: BorderRadius.circular(14.r),
                        child: Container(
                          height: 48.h,
                          decoration: BoxDecoration(
                            gradient: AppColors.primaryGradient,
                            borderRadius: BorderRadius.circular(14.r),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.deepForestGreen
                                    .withValues(alpha: 0.28),
                                blurRadius: 12.r,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Center(
                            child: Text(
                              'Confirm Date'.tr,
                              style: AppTypography.primaryButton.copyWith(
                                fontSize: 14.5.sp,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(20.w, 14.h, 20.w, 18.h),
      decoration: BoxDecoration(
        gradient: AppColors.forestCharcoalGradient,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.22),
                borderRadius: BorderRadius.circular(2.r),
              ),
            ),
          ),
          SizedBox(height: 14.h),
          Text(
            'SELECT DATE OF BIRTH'.tr,
            style: AppTypography.welcomeLabel.copyWith(
              fontSize: 10.5.sp,
              color: AppColors.champagneGold,
              letterSpacing: 1.2,
            ),
          ),
          SizedBox(height: 6.h),
          Obx(() {
            final dob = controller.selectedDob.value;
            final age = DateTime.now().year - dob.year;
            final isYearOpen = controller.isYearPickerOpen.value;
            return Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${dob.day} ${_shortMonths[dob.month - 1].tr} ${dob.year}',
                        style: AppTypography.sectionTitle.copyWith(
                          fontSize: 24.sp,
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        'Age: @age years • Minimum 18+ required'
                            .trParams({'age': '$age'}),
                        style: TextStyle(
                          fontSize: 11.sp,
                          color: AppColors.stone,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                InkWell(
                  onTap: controller.toggleYearPicker,
                  borderRadius: BorderRadius.circular(12.r),
                  child: Container(
                    padding:
                        EdgeInsets.symmetric(horizontal: 12.w, vertical: 7.h),
                    decoration: BoxDecoration(
                      color: isYearOpen
                          ? AppColors.champagneGold
                          : AppColors.champagneGold.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(12.r),
                      border: Border.all(
                        color: AppColors.champagneGold.withValues(alpha: 0.65),
                        width: 1.w,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${dob.year}',
                          style: TextStyle(
                            fontSize: 13.sp,
                            fontWeight: FontWeight.w800,
                            color: isYearOpen
                                ? AppColors.forestCharcoal
                                : AppColors.champagneGold,
                          ),
                        ),
                        SizedBox(width: 4.w),
                        Icon(
                          isYearOpen
                              ? Icons.keyboard_arrow_up_rounded
                              : Icons.keyboard_arrow_down_rounded,
                          size: 16.sp,
                          color: isYearOpen
                              ? AppColors.forestCharcoal
                              : AppColors.champagneGold,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          }),
        ],
      ),
    );
  }

  Widget _buildYearGrid() {
    final maxYear = controller.maxDobDate.year;
    final years = List.generate(maxYear - 1949, (i) => maxYear - i);
    final selectedYear = controller.selectedDob.value.year;

    return SizedBox(
      height: 256.h,
      child: GridView.builder(
        itemCount: years.length,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4,
          mainAxisSpacing: 8.h,
          crossAxisSpacing: 8.w,
          childAspectRatio: 2.0,
        ),
        itemBuilder: (context, index) {
          final year = years[index];
          final isSelected = year == selectedYear;
          return InkWell(
            onTap: () => controller.selectDobYear(year),
            borderRadius: BorderRadius.circular(12.r),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.deepForestGreen
                    : AppColors.softWhite,
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(
                  color: isSelected
                      ? AppColors.champagneGold
                      : AppColors.warmBeige,
                  width: isSelected ? 1.4.w : 1.w,
                ),
              ),
              child: Center(
                child: Text(
                  '$year',
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight:
                        isSelected ? FontWeight.w800 : FontWeight.w600,
                    color: isSelected ? Colors.white : AppColors.nearBlack,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildMonthCalendar() {
    final monthDate = controller.calendarMonth.value;
    final selected = controller.selectedDob.value;
    final maxDob = controller.maxDobDate;
    final daysInMonth = DateTime(monthDate.year, monthDate.month + 1, 0).day;
    final firstWeekdayOffset = monthDate.weekday - 1; // Mon = 0 .. Sun = 6

    return Container(
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: AppColors.softWhite,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: AppColors.warmBeige, width: 1.w),
      ),
      child: Column(
        children: [
          // Month Navigation Bar
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildNavButton(
                icon: Iconsax.arrow_left_2,
                onTap: () => controller.changeCalendarMonth(-1),
              ),
              InkWell(
                onTap: controller.toggleYearPicker,
                borderRadius: BorderRadius.circular(10.r),
                child: Padding(
                  padding:
                      EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${_months[monthDate.month - 1].tr} ${monthDate.year}',
                        style: AppTypography.headingLarge.copyWith(
                          fontSize: 15.sp,
                          color: AppColors.nearBlack,
                        ),
                      ),
                      SizedBox(width: 4.w),
                      Icon(
                        Icons.arrow_drop_down_rounded,
                        size: 20.sp,
                        color: AppColors.deepForestGreen,
                      ),
                    ],
                  ),
                ),
              ),
              _buildNavButton(
                icon: Iconsax.arrow_right_3,
                onTap: () => controller.changeCalendarMonth(1),
              ),
            ],
          ),
          SizedBox(height: 12.h),

          // Weekday Headers
          Row(
            children: _weekdays
                .map(
                  (w) => Expanded(
                    child: Center(
                      child: Text(
                        w,
                        style: TextStyle(
                          fontSize: 11.sp,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
          SizedBox(height: 8.h),

          // Day Grid
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: firstWeekdayOffset + daysInMonth,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 4.h,
              crossAxisSpacing: 4.w,
              childAspectRatio: 1.05,
            ),
            itemBuilder: (context, index) {
              if (index < firstWeekdayOffset) {
                return const SizedBox.shrink();
              }
              final dayNum = index - firstWeekdayOffset + 1;
              final dayDate = DateTime(monthDate.year, monthDate.month, dayNum);
              final isDisabled = dayDate.isAfter(maxDob);
              final isSelected = selected.year == dayDate.year &&
                  selected.month == dayDate.month &&
                  selected.day == dayDate.day;

              return InkWell(
                onTap: isDisabled
                    ? null
                    : () => controller.selectDobDay(dayDate),
                borderRadius: BorderRadius.circular(12.r),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 140),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.deepForestGreen
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(12.r),
                    border: isSelected
                        ? Border.all(
                            color: AppColors.champagneGold,
                            width: 1.2.w,
                          )
                        : null,
                  ),
                  child: Center(
                    child: Text(
                      '$dayNum',
                      style: TextStyle(
                        fontSize: 12.5.sp,
                        fontWeight:
                            isSelected ? FontWeight.w800 : FontWeight.w600,
                        color: isSelected
                            ? Colors.white
                            : isDisabled
                                ? AppColors.warmBeige
                                : AppColors.nearBlack,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildNavButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10.r),
      child: Container(
        width: 34.r,
        height: 34.r,
        decoration: BoxDecoration(
          color: AppColors.stone,
          borderRadius: BorderRadius.circular(10.r),
        ),
        child: Icon(icon, size: 16.sp, color: AppColors.nearBlack),
      ),
    );
  }
}
