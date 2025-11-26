// lib/screens/filter_search_screen.dart
import 'package:flutter/material.dart';
import 'search_loading_screen.dart';
import '../services/matching_service.dart';

class FilterSearchScreen extends StatefulWidget {
  @override
  State<FilterSearchScreen> createState() => _FilterSearchScreenState();
}

class _FilterSearchScreenState extends State<FilterSearchScreen> {
  // MULTI-SELECT
  List<String> selectedCourses = [];
  List<String> selectedAreas = [];

  // SINGLE-SELECT
  String? selectedSessionStatus;
  String? selectedTeachingMode;
  String? selectedSessionType;

  // DROPDOWN TOGGLES
  bool showCourses = false;
  bool showAreas = false;
  bool showSessionStatus = false;
  bool showTeachingMode = false;
  bool showSessionType = false;

  final List<String> courseOptions = [
    "Filipino", "English", "Science", "Social Studies", "History",
    "Biology", "Chemistry", "Physics", "Computer Science",
    "Trigonometry", "Arts"
  ];

  final List<String> localAreas = [
    "Legazpi City", "Ligao City", "Tabaco City", "Bacacay", "Camalig",
    "Daraga", "Guinobatan", "Jovellar", "Libon", "Malilipot",
    "Malinao", "Manito", "Oas", "Pio Duran", "Polangui",
    "Rapu-rapu", "Santo Domingo", "Tiwi"
  ];

  final List<String> sessionStatus = ["Available", "In-Session", "Away", "All"];
  final List<String> teachingMode = ["Online", "In-person", "Both"];
  final List<String> sessionType = ["Individual Session", "Group Session", "Both"];

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: Colors.redAccent,
      ),
    );
  }

  bool _noFiltersChosen() {
    return selectedCourses.isEmpty &&
        selectedAreas.isEmpty &&
        selectedSessionStatus == null &&
        selectedTeachingMode == null &&
        selectedSessionType == null;
  }

  @override
  Widget build(BuildContext context) {
    final purple = Color(0xFF7B61FF);

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text("Filter & Search", style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: purple,
        foregroundColor: Colors.white,
      ),

      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            _dropdownButton(
              label: "Courses",
              expanded: showCourses,
              onTap: () => setState(() => showCourses = !showCourses),
              child: showCourses
                  ? _multiSelectList(courseOptions, selectedCourses)
                  : SizedBox(),
            ),

            SizedBox(height: 18),

            _dropdownButton(
              label: "Local Areas",
              expanded: showAreas,
              onTap: () => setState(() => showAreas = !showAreas),
              child: showAreas
                  ? _multiSelectList(localAreas, selectedAreas)
                  : SizedBox(),
            ),

            SizedBox(height: 18),

            _dropdownButton(
              label: "Session Status",
              expanded: showSessionStatus,
              onTap: () => setState(() => showSessionStatus = !showSessionStatus),
              child: showSessionStatus
                  ? _singleSelectList(sessionStatus, selectedSessionStatus,
                      (v) => setState(() => selectedSessionStatus = v))
                  : SizedBox(),
            ),

            SizedBox(height: 18),

            _dropdownButton(
              label: "Teaching Mode",
              expanded: showTeachingMode,
              onTap: () => setState(() => showTeachingMode = !showTeachingMode),
              child: showTeachingMode
                  ? _singleSelectList(teachingMode, selectedTeachingMode,
                      (v) => setState(() => selectedTeachingMode = v))
                  : SizedBox(),
            ),

            SizedBox(height: 18),

            _dropdownButton(
              label: "Session Type",
              expanded: showSessionType,
              onTap: () => setState(() => showSessionType = !showSessionType),
              child: showSessionType
                  ? _singleSelectList(sessionType, selectedSessionType,
                      (v) => setState(() => selectedSessionType = v))
                  : SizedBox(),
            ),

            SizedBox(height: 40),

            /// BUTTONS
            Row(
              children: [
                _roundedButton(
                  label: "Back",
                  color: Colors.grey[400]!,
                  onTap: () => Navigator.pop(context),
                ),
                SizedBox(width: 12),
                _roundedButton(
                  label: "Find",
                  color: purple,
                  onTap: () {
                    /// -----------------------------
                    /// VALIDATION CHECKS
                    /// -----------------------------

                    if (_noFiltersChosen()) {
                      _showError("Please choose at least one filter option before searching.");
                      return;
                    }

                    if (selectedCourses.isEmpty) {
                      _showError("Please select at least one course.");
                      return;
                    }
                    if (selectedAreas.isEmpty) {
                      _showError("Please select at least one local area.");
                      return;
                    }


                    /// -----------------------------
                    /// PROCEED TO SEARCH
                    /// -----------------------------
                    final criteria = FilterCriteria(
                      courses: selectedCourses,
                      localAreas: selectedAreas,
                      sessionStatus: selectedSessionStatus,
                      teachingMode: selectedTeachingMode,
                      sessionType: selectedSessionType,
                    );

                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => SearchLoadingScreen(criteria: criteria)),
                    );
                  },
                ),
              ],
            ),

            SizedBox(height: 30),

            Center(
              child: Image.asset(
                "assets/images/DiscereLogoB.png",
                width: 110,
                height: 110,
                fit: BoxFit.contain,
              ),
            ),

            SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // ----------------------------------------
  // DROPDOWN SECTION
  // ----------------------------------------
  Widget _dropdownButton({
    required String label,
    required bool expanded,
    required VoidCallback onTap,
    required Widget child,
  }) {
    return AnimatedContainer(
      duration: Duration(milliseconds: 200),
      padding: EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: onTap,
            child: Row(
              children: [
                Expanded(
                  child: Text(label,
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
                Icon(
                  expanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                  size: 28,
                ),
              ],
            ),
          ),

          AnimatedSwitcher(
            duration: Duration(milliseconds: 250),
            child: expanded
                ? Padding(
              padding: const EdgeInsets.only(top: 12.0),
              child: child,
            )
                : SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  // ----------------------------------------
  // MULTI-SELECT
  // ----------------------------------------
  Widget _multiSelectList(List<String> options, List<String> selectedValues) {
    return Wrap(
      spacing: 8,
      children: options.map((option) {
        final isSelected = selectedValues.contains(option);
        return FilterChip(
          label: Text(option),
          selected: isSelected,
          onSelected: (bool selected) {
            setState(() {
              if (selected) {
                selectedValues.add(option);
              } else {
                selectedValues.remove(option);
              }
            });
          },
        );
      }).toList(),
    );
  }

  // ----------------------------------------
  // SINGLE-SELECT
  // ----------------------------------------
  Widget _singleSelectList(
      List<String> options, String? selectedValue, Function(String) onChanged) {
    return Wrap(
      spacing: 8,
      children: options.map((option) {
        final isSelected = option == selectedValue;
        return ChoiceChip(
          label: Text(option),
          selected: isSelected,
          selectedColor: Colors.purple[300],
          onSelected: (_) => onChanged(option),
        );
      }).toList(),
    );
  }

  // ----------------------------------------
  // BUTTON
  // ----------------------------------------
  Widget _roundedButton({
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: Container(
        height: 50,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: color,
            shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
          onPressed: onTap,
          child: Text(label,
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        ),
      ),
    );
  }
}
