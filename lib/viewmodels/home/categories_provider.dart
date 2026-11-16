import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/models/service_category_model.dart';

class ClientCategoriesNotifier extends Notifier<List<ServiceCategorySection>> {
  @override
  List<ServiceCategorySection> build() {
    return [
      // Section 1: Home Services (converted from Roman Urdu "Ghar ke Kaam")
      const ServiceCategorySection(
        title: 'Home Services',
        items: [
          ServiceCategoryItem(
            id: 'maid',
            englishName: 'Maid',
            urduName: 'کام والی',
            workerCount: 14,
            icon: Icons.person_outline,
            iconBgColor: Color(0xFFFDE8EE),
            iconColor: Color(0xFFE11D48),
          ),
          ServiceCategoryItem(
            id: 'cook',
            englishName: 'Cook',
            urduName: 'باورچی',
            workerCount: 8,
            icon: Icons.soup_kitchen_outlined,
            iconBgColor: Color(0xFFFDE8EE),
            iconColor: Color(0xFFE11D48),
          ),
          ServiceCategoryItem(
            id: 'driver',
            englishName: 'Driver',
            urduName: 'ڈرائیور',
            workerCount: 12,
            icon: Icons.directions_car_outlined,
            iconBgColor: Color(0xFFFDE8EE),
            iconColor: Color(0xFFE11D48),
          ),
          ServiceCategoryItem(
            id: 'guard',
            englishName: 'Guard',
            urduName: 'چوکیدار',
            workerCount: 6,
            icon: Icons.shield_outlined,
            iconBgColor: Color(0xFFFDE8EE),
            iconColor: Color(0xFFE11D48),
          ),
          ServiceCategoryItem(
            id: 'gardener',
            englishName: 'Gardener',
            urduName: 'مالی',
            workerCount: 5,
            icon: Icons.local_florist_outlined,
            iconBgColor: Color(0xFFFDE8EE),
            iconColor: Color(0xFFE11D48),
          ),
          ServiceCategoryItem(
            id: 'helper',
            englishName: 'Helper',
            urduName: 'مزدور',
            workerCount: 19,
            icon: Icons.groups_outlined,
            iconBgColor: Color(0xFFFDE8EE),
            iconColor: Color(0xFFE11D48),
          ),
        ],
      ),

      // Section 2: Skilled Trades
      const ServiceCategorySection(
        title: 'Skilled Trades',
        subtitleBanner: 'Lowest rates & best verified workers',
        items: [
          ServiceCategoryItem(
            id: 'electrician',
            englishName: 'Electrician',
            urduName: 'بجلی والا',
            workerCount: 45,
            startingPrice: 500,
            icon: Icons.bolt_rounded,
            iconBgColor: Color(0xFFFEE2E2),
            iconColor: Color(0xFFEF4444),
          ),
          ServiceCategoryItem(
            id: 'plumber',
            englishName: 'Plumber',
            urduName: 'نل والا',
            workerCount: 38,
            startingPrice: 400,
            icon: Icons.water_drop_outlined,
            iconBgColor: Color(0xFFE0F2FE),
            iconColor: Color(0xFF0284C7),
          ),
          ServiceCategoryItem(
            id: 'carpenter',
            englishName: 'Carpenter',
            urduName: 'مستری',
            workerCount: 29,
            startingPrice: 600,
            icon: Icons.hardware_outlined,
            iconBgColor: Color(0xFFFEF3C7),
            iconColor: Color(0xFFD97706),
          ),
          ServiceCategoryItem(
            id: 'painter',
            englishName: 'Painter',
            urduName: 'رنگ والا',
            workerCount: 22,
            startingPrice: 450,
            icon: Icons.format_paint_outlined,
            iconBgColor: Color(0xFFCFFAFE),
            iconColor: Color(0xFF0891B2),
          ),
          ServiceCategoryItem(
            id: 'ac_technician',
            englishName: 'AC Technician',
            urduName: 'اے سی والا',
            workerCount: 31,
            startingPrice: 800,
            icon: Icons.ac_unit_rounded,
            iconBgColor: Color(0xFFF1F5F9),
            iconColor: Color(0xFF475569),
          ),
          ServiceCategoryItem(
            id: 'welder',
            englishName: 'Welder',
            urduName: 'ویلڈر',
            workerCount: 18,
            startingPrice: 700,
            icon: Icons.local_fire_department_outlined,
            iconBgColor: Color(0xFFFFEDD5),
            iconColor: Color(0xFFEA580C),
          ),
          ServiceCategoryItem(
            id: 'grill_builder',
            englishName: 'Grill Builder',
            urduName: 'گرل والا',
            workerCount: 15,
            startingPrice: 750,
            icon: Icons.grid_view_rounded,
            iconBgColor: Color(0xFFDCFCE7),
            iconColor: Color(0xFF16A34A),
          ),
        ],
      ),
    ];
  }
}

final clientCategoriesProvider =
    NotifierProvider<ClientCategoriesNotifier, List<ServiceCategorySection>>(
  ClientCategoriesNotifier.new,
);

