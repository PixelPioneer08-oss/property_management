import 'package:flutter/material.dart';
import 'package:visit/property_list_page.dart';

class PropertyFilterPage extends StatefulWidget {
  final String category;

  const PropertyFilterPage({super.key, required this.category});

  @override
  _PropertyFilterPageState createState() => _PropertyFilterPageState();
}

class _PropertyFilterPageState extends State<PropertyFilterPage> {
  double minPrice = 0;
  double maxPrice = 50000;
  double minArea = 0;
  double maxArea = 10000;
  String? selectedFurnishing;
  String? selectedProjectStatus;
  String? selectedListedBy;
  String? selectedSorting;

  final TextEditingController locationController = TextEditingController();

  final List<String> flatFacingOptions = ['East', 'West', 'North', 'South'];
  final List<String> buildingFacingOptions = ['East', 'West', 'North', 'South'];

  final List<String> selectedFlatFacings = [];
  final List<String> selectedBuildingFacings = [];

  bool nearToMainRoad = false;
  bool noRoadHit = false;
  bool resale = false;
  bool newProperty = false;

  // Define color scheme
  static const Color primaryColor = Color(0xFF2E5BFF);
  static const Color secondaryColor = Color(0xFF6C7CE7);
  static const Color accentColor = Color(0xFFE8F2FF);
  static const Color textPrimary = Color(0xFF1A1D29);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color cardBackground = Color(0xFFFAFBFC);

  @override
  void dispose() {
    locationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: _buildAppBar(),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          children: [
            _buildHeaderSection(),
            _buildFiltersSection(),
            _buildBottomButton(),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      elevation: 0,
      backgroundColor: Colors.white,
      foregroundColor: textPrimary,
      title: Text(
        "${widget.category} Filters",
        style: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: textPrimary,
        ),
      ),
      leading: IconButton(
        icon: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: accentColor,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.arrow_back_ios_new, size: 16),
        ),
        onPressed: () => Navigator.pop(context),
      ),
      actions: [
        IconButton(
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: accentColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.refresh, size: 18),
          ),
          onPressed: _resetFilters,
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildHeaderSection() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [primaryColor, secondaryColor],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: primaryColor.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Find Your Perfect Property',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Use filters below to narrow down your search',
            style: TextStyle(
              fontSize: 14,
              color: Colors.white.withOpacity(0.9),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFiltersSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          _buildLocationSection(),
          const SizedBox(height: 20),
          _buildFacingSection(),
          const SizedBox(height: 20),
          _buildPriceSection(),
          const SizedBox(height: 20),
          _buildAreaSection(),
          const SizedBox(height: 20),
          _buildFurnishingSection(),
          const SizedBox(height: 20),
          _buildProjectStatusSection(),
          const SizedBox(height: 20),
          _buildListedBySection(),
          const SizedBox(height: 20),
          _buildSortingSection(),
          const SizedBox(height: 20),
          _buildAdditionalFiltersSection(),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildSectionCard({
    required String title,
    required Widget child,
    IconData? icon,
  }) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (icon != null) ...[
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: accentColor,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(icon, size: 18, color: primaryColor),
                  ),
                  const SizedBox(width: 12),
                ],
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: textPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            child,
          ],
        ),
      ),
    );
  }

  Widget _buildLocationSection() {
    return _buildSectionCard(
      title: 'Location',
      icon: Icons.location_on_outlined,
      child: Container(
        decoration: BoxDecoration(
          color: cardBackground,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: TextField(
          controller: locationController,
          decoration: InputDecoration(
            hintText: 'Enter location or area...',
            hintStyle: TextStyle(color: textSecondary, fontSize: 14),
            border: InputBorder.none,
            contentPadding: const EdgeInsets.all(16),
            prefixIcon: Icon(Icons.search, color: textSecondary),
          ),
        ),
      ),
    );
  }

  Widget _buildFacingSection() {
    return _buildSectionCard(
      title: 'Property Facing',
      icon: Icons.compass_calibration_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Flat Facing',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: flatFacingOptions.map((option) {
              return _buildEnhancedChoiceChip(
                label: option,
                selected: selectedFlatFacings.contains(option),
                onSelected: (selected) {
                  setState(() {
                    if (selected) {
                      selectedFlatFacings.add(option);
                    } else {
                      selectedFlatFacings.remove(option);
                    }
                  });
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 20),
          const Text(
            'Building Facing',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: buildingFacingOptions.map((option) {
              return _buildEnhancedChoiceChip(
                label: option,
                selected: selectedBuildingFacings.contains(option),
                onSelected: (selected) {
                  setState(() {
                    if (selected) {
                      selectedBuildingFacings.add(option);
                    } else {
                      selectedBuildingFacings.remove(option);
                    }
                  });
                },
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildPriceSection() {
    return _buildSectionCard(
      title: 'Price Range (per sqft)',
      icon: Icons.currency_rupee,
      child: Column(
        children: [
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: primaryColor,
              inactiveTrackColor: Colors.grey.shade300,
              thumbColor: primaryColor,
              overlayColor: primaryColor.withOpacity(0.2),
              valueIndicatorColor: primaryColor,
              rangeThumbShape: const RoundRangeSliderThumbShape(
                enabledThumbRadius: 12,
              ),
            ),
            child: RangeSlider(
              values: RangeValues(minPrice, maxPrice),
              min: 0,
              max: 500000,
              divisions: 1000,
              onChanged: (values) {
                setState(() {
                  minPrice = values.start;
                  maxPrice = values.end;
                });
              },
              labels: RangeLabels(
                '₹${_formatNumber(minPrice)}',
                '₹${_formatNumber(maxPrice)}',
              ),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: accentColor.withOpacity(0.3),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '₹${_formatNumber(minPrice)}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: primaryColor,
                  ),
                ),
                const Text(' — ', style: TextStyle(color: textSecondary)),
                Text(
                  '₹${_formatNumber(maxPrice)}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: primaryColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAreaSection() {
    return _buildSectionCard(
      title: 'Super Built-Up Area',
      icon: Icons.square_foot,
      child: Column(
        children: [
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: secondaryColor,
              inactiveTrackColor: Colors.grey.shade300,
              thumbColor: secondaryColor,
              overlayColor: secondaryColor.withOpacity(0.2),
              valueIndicatorColor: secondaryColor,
              rangeThumbShape: const RoundRangeSliderThumbShape(
                enabledThumbRadius: 12,
              ),
            ),
            child: RangeSlider(
              values: RangeValues(minArea, maxArea),
              min: 0,
              max: 10000,
              divisions: 1000,
              onChanged: (values) {
                setState(() {
                  minArea = values.start;
                  maxArea = values.end;
                });
              },
              labels: RangeLabels(
                '${minArea.toStringAsFixed(0)} sqft',
                '${maxArea.toStringAsFixed(0)} sqft',
              ),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: secondaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${minArea.toStringAsFixed(0)} sqft',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: secondaryColor,
                  ),
                ),
                const Text(' — ', style: TextStyle(color: textSecondary)),
                Text(
                  '${maxArea.toStringAsFixed(0)} sqft',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: secondaryColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFurnishingSection() {
    return _buildSectionCard(
      title: 'Furnishing Status',
      icon: Icons.chair_outlined,
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: ['Furnished', 'Unfurnished', 'Semi-Furnished'].map((option) {
          return _buildEnhancedOptionButton(
            label: option,
            selected: selectedFurnishing == option,
            onTap: () => setState(() => selectedFurnishing = option),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildProjectStatusSection() {
    return _buildSectionCard(
      title: 'Project Status',
      icon: Icons.construction_outlined,
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children:
            ['Under Construction', 'Ready to Move', 'Pre Launch'].map((option) {
          return _buildEnhancedOptionButton(
            label: option,
            selected: selectedProjectStatus == option,
            onTap: () => setState(() => selectedProjectStatus = option),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildListedBySection() {
    return _buildSectionCard(
      title: 'Listed By',
      icon: Icons.person_outline,
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: ['Mana Illu', 'Owner', 'Dealer', 'Builder'].map((option) {
          return _buildEnhancedOptionButton(
            label: option,
            selected: selectedListedBy == option,
            onTap: () => setState(() => selectedListedBy = option),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildSortingSection() {
    return _buildSectionCard(
      title: 'Sort By',
      icon: Icons.sort,
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: ['Newest', 'Oldest', 'Price: Low to High', 'Distance']
            .map((option) {
          return _buildEnhancedOptionButton(
            label: option,
            selected: selectedSorting == option,
            onTap: () => setState(() => selectedSorting = option),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildAdditionalFiltersSection() {
    return _buildSectionCard(
      title: 'Additional Filters',
      icon: Icons.filter_alt_outlined,
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _buildToggleCard(
                  title: 'Near Main Road',
                  subtitle: 'Easy accessibility',
                  value: nearToMainRoad,
                  onChanged: (value) => setState(() => nearToMainRoad = value),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildToggleCard(
                  title: 'No Road Hit',
                  subtitle: 'Quiet location',
                  value: noRoadHit,
                  onChanged: (value) => setState(() => noRoadHit = value),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildToggleCard(
                  title: 'Resale',
                  subtitle: 'Pre-owned property',
                  value: resale,
                  onChanged: (value) => setState(() => resale = value),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildToggleCard(
                  title: 'New Property',
                  subtitle: 'Brand new',
                  value: newProperty,
                  onChanged: (value) => setState(() => newProperty = value),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildToggleCard({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: value ? primaryColor.withOpacity(0.1) : cardBackground,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: value ? primaryColor : Colors.grey.shade300,
            width: value ? 2 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: value ? primaryColor : textPrimary,
                    ),
                  ),
                ),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    color: value ? primaryColor : Colors.transparent,
                    border: Border.all(
                      color: value ? primaryColor : Colors.grey.shade400,
                      width: 2,
                    ),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: value
                      ? const Icon(Icons.check, size: 14, color: Colors.white)
                      : null,
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 12,
                color: value ? primaryColor.withOpacity(0.8) : textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEnhancedChoiceChip({
    required String label,
    required bool selected,
    required ValueChanged<bool> onSelected,
  }) {
    return GestureDetector(
      onTap: () => onSelected(!selected),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? primaryColor : cardBackground,
          borderRadius: BorderRadius.circular(25),
          border: Border.all(
            color: selected ? primaryColor : Colors.grey.shade300,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: selected ? Colors.white : textPrimary,
          ),
        ),
      ),
    );
  }

  Widget _buildEnhancedOptionButton({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: selected ? primaryColor : cardBackground,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? primaryColor : Colors.grey.shade300,
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: primaryColor.withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: selected ? Colors.white : textPrimary,
          ),
        ),
      ),
    );
  }

  Widget _buildBottomButton() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Container(
          width: double.infinity,
          height: 56,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [primaryColor, secondaryColor],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: primaryColor.withOpacity(0.4),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: _navigateToPropertyList,
              child: const Center(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.search, color: Colors.white, size: 20),
                    SizedBox(width: 8),
                    Text(
                      'View Properties',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _formatNumber(double number) {
    if (number >= 100000) {
      return '${(number / 100000).toStringAsFixed(1)}L';
    } else if (number >= 1000) {
      return '${(number / 1000).toStringAsFixed(1)}K';
    } else {
      return number.toStringAsFixed(0);
    }
  }

  void _resetFilters() {
    setState(() {
      minPrice = 0;
      maxPrice = 50000;
      minArea = 0;
      maxArea = 10000;
      selectedFurnishing = null;
      selectedProjectStatus = null;
      selectedListedBy = null;
      selectedSorting = null;
      locationController.clear();
      selectedFlatFacings.clear();
      selectedBuildingFacings.clear();
      nearToMainRoad = false;
      noRoadHit = false;
      resale = false;
      newProperty = false;
    });
  }

  void _navigateToPropertyList() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PropertyListPage(
          location: locationController.text,
          minPrice: minPrice,
          maxPrice: maxPrice,
          minArea: minArea,
          maxArea: maxArea,
          selectedFurnishing: selectedFurnishing ?? '',
          selectedProjectStatus: selectedProjectStatus ?? '',
          selectedListedBy: selectedListedBy ?? '',
          selectedSorting: selectedSorting ?? '',
          selectedFlatFacings: List<String>.from(selectedFlatFacings),
          selectedBuildingFacings: List<String>.from(selectedBuildingFacings),
          nearToMainRoad: nearToMainRoad,
          noRoadHit: noRoadHit,
          resale: resale,
          newProperty: newProperty,
          builtupArea: '',
        ),
      ),
    );
  }
}
