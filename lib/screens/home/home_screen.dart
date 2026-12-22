
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../core/theme/theme_controller.dart';
import '../../bottom_navbar.dart';
import '../../services/location_search_service.dart';
import 'widgets/crime_map.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int selectedIndex = 0;
  bool isNight = false;

  String selectedReportType = 'All reports';

  final TextEditingController searchController =
      TextEditingController();

  final DraggableScrollableController panelController =
      DraggableScrollableController();

  final MapController mapController = MapController();

  int searchRequestId = 0;

  // --------------------------------------------------
  // SAMPLE CRIME DATA
  // --------------------------------------------------

  final List<Map<String, dynamic>> crimes = [
    {
      'title': 'Theft',
      'area': 'Andheri West',
      'location': 'Near Andheri Railway Station',
      'date': 'Sample date',
      'severity': 'Medium',
      'color': Colors.orange,
      'icon': Icons.shopping_bag_outlined,
    },
    {
      'title': 'Assault',
      'area': 'Bandra West',
      'location': 'Near Linking Road',
      'date': 'Sample date',
      'severity': 'High',
      'color': Colors.red,
      'icon': Icons.warning_amber_rounded,
    },
    {
      'title': 'Pickpocketing',
      'area': 'Dadar',
      'location': 'Near Dadar Railway Station',
      'date': 'Sample date',
      'severity': 'Low',
      'color': Colors.amber,
      'icon': Icons.person_search_outlined,
    },
    {
      'title': 'Robbery',
      'area': 'Kurla',
      'location': 'Near Kurla Market',
      'date': 'Sample date',
      'severity': 'High',
      'color': Colors.red,
      'icon': Icons.security_outlined,
    },
  ];

  @override
  void dispose() {
    searchController.dispose();
    panelController.dispose();
    super.dispose();
  }

  // --------------------------------------------------
  // FILTERED CRIME RECORDS
  // --------------------------------------------------

  List<Map<String, dynamic>> get filteredCrimes {
    if (selectedReportType == 'Civic issues') {
      return [];
    }

    final query = searchController.text.toLowerCase().trim();

    return crimes.where((crime) {
      return crime['title']
              .toString()
              .toLowerCase()
              .contains(query) ||
          crime['area']
              .toString()
              .toLowerCase()
              .contains(query) ||
          crime['location']
              .toString()
              .toLowerCase()
              .contains(query);
    }).toList();
  }

  // --------------------------------------------------
  // MAIN BUILD
  // --------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          final panelWidth = constraints.maxWidth < 392
              ? constraints.maxWidth - 32
              : 360.0;

          final topOffset =
              MediaQuery.of(context).padding.top + 12;

          return Stack(
            children: [
              // FULL-SCREEN MAP
              Positioned.fill(
                child: CrimeMap(
                  mapController: mapController,
                ),
              ),

              // LEFT HEADER AND SEARCH BAR
              Positioned(
                left: 16,
                top: topOffset,
                width: panelWidth,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildHeader(),
                    const SizedBox(height: 12),
                    _buildSearchBar(),
                  ],
                ),
              ),

              // DRAGGABLE CRIME REPORTS PANEL
              if (selectedIndex == 0)
                Positioned(
                  left: 16,
                  top: topOffset + 125,
                  bottom: 12,
                  width: panelWidth,
                  child: DraggableScrollableSheet(
                    controller: panelController,
                    initialChildSize: 0.14,
                    minChildSize: 0.09,
                    maxChildSize: 0.70,
                    snap: true,
                    snapSizes: const [
                      0.09,
                      0.14,
                      0.70,
                    ],
                    builder: (context, scrollController) {
                      return _buildDraggablePanel(
                        scrollController,
                      );
                    },
                  ),
                ),

              // RIGHT-SIDE MAP TOOLBAR
              if (selectedIndex == 0)
                Positioned(
                  right: 16,
                  bottom: 48,
                  child: _buildMapControls(),
                ),

              // OTHER NAVIGATION PAGES
              if (selectedIndex != 0)
                Positioned.fill(
                  child: Container(
                    color: Theme.of(context)
                        .scaffoldBackgroundColor,
                    child: Center(
                      child: Text(
                        selectedIndex == 1
                            ? 'Safe Route'
                            : selectedIndex == 2
                                ? 'Analytics'
                                : 'Profile',
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall,
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),

      bottomNavigationBar: BottomNavbar(
        selectedIndex: selectedIndex,
        onChanged: (index) {
          setState(() {
            selectedIndex = index;
          });
        },
      ),
    );
  }

  // --------------------------------------------------
  // HEADER
  // --------------------------------------------------

  Widget _buildHeader() {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: const Color(0xFF087F8C),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(
            Icons.shield_outlined,
            color: Colors.white,
            size: 25,
          ),
        ),

        const SizedBox(width: 10),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'AREA SAFETY',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                    ),
              ),
              const Text(
                'Crime mapping & analysis',
                style: TextStyle(fontSize: 11),
              ),
            ],
          ),
        ),

        _headerButton(
          Icons.notifications_none,
          () {},
        ),

        const SizedBox(width: 8),

        _headerButton(
          Theme.of(context).brightness == Brightness.light
              ? Icons.dark_mode_outlined
              : Icons.light_mode_outlined,
          () {
            themeModeNotifier.value =
                themeModeNotifier.value == ThemeMode.light
                    ? ThemeMode.dark
                    : ThemeMode.light;
          },
        ),
      ],
    );
  }

  // --------------------------------------------------
  // SEARCH BAR WITH LOCATION SUGGESTIONS
  // --------------------------------------------------

  Widget _buildSearchBar() {
    return Autocomplete<LocationSuggestion>(
      displayStringForOption: (option) => option.name,

      optionsBuilder: (textEditingValue) async {
        final query = textEditingValue.text.trim();

        if (query.length < 2) {
          return const Iterable<LocationSuggestion>.empty();
        }

        final requestId = ++searchRequestId;

        // Debounce search requests.
        await Future.delayed(
          const Duration(milliseconds: 350),
        );

        if (requestId != searchRequestId) {
          return const Iterable<LocationSuggestion>.empty();
        }

        final results =
            await LocationSearchService.search(query);

        if (requestId != searchRequestId) {
          return const Iterable<LocationSuggestion>.empty();
        }

        return results;
      },

      onSelected: (location) {
        searchController.text = location.name;

        FocusScope.of(context).unfocus();

        mapController.move(
          LatLng(
            location.latitude,
            location.longitude,
          ),
          15,
        );

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Showing ${location.name}'),
            duration: const Duration(seconds: 2),
          ),
        );
      },

      fieldViewBuilder: (
        context,
        controller,
        focusNode,
        onFieldSubmitted,
      ) {
        return TextField(
          controller: controller,
          focusNode: focusNode,

          onChanged: (value) {
            searchController.text = value;
            setState(() {});
          },

          decoration: InputDecoration(
            hintText: 'Search any area in Mumbai...',
            prefixIcon: const Icon(Icons.search),

            suffixIcon: controller.text.isNotEmpty
            ? IconButton(
             icon: const Icon(Icons.close),
             onPressed: () {
               controller.clear();
               searchController.clear();
               searchRequestId++;
               setState(() {});
             },
            )
            : null,

            filled: true,
            fillColor: Theme.of(context).cardColor,

            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),

            contentPadding:
                const EdgeInsets.symmetric(vertical: 14),
          ),
        );
      },

      optionsViewBuilder: (context, onSelected, options) {
        final results = options.toList();

        return Align(
          alignment: Alignment.topLeft,
          child: Material(
            elevation: 6,
            borderRadius: BorderRadius.circular(12),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxHeight: 320,
                maxWidth: 360,
              ),
              child: ListView.separated(
                padding: EdgeInsets.zero,
                shrinkWrap: true,
                itemCount: results.length,

                separatorBuilder: (_, __) =>
                    const Divider(height: 1),

                itemBuilder: (context, index) {
                  final location = results[index];

                  return ListTile(
                    leading: const Icon(
                      Icons.location_on_outlined,
                      color: Color(0xFF087F8C),
                    ),

                    title: Text(
                      location.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),

                    subtitle: location.address.isEmpty
                        ? const Text('Mumbai region')
                        : Text(
                            location.address,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),

                    onTap: () => onSelected(location),
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }

  // --------------------------------------------------
  // MAP TOOLBAR
  // --------------------------------------------------

  Widget _buildMapControls() {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: Colors.grey.withOpacity(0.3),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.18),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),

      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ZOOM IN
          _mapControlButton(
            Icons.add,
            'Zoom in',
            () {
              final camera = mapController.camera;

              mapController.move(
                camera.center,
                (camera.zoom + 1)
                    .clamp(9.0, 19.0)
                    .toDouble(),
              );
            },
          ),

          _mapControlDivider(),

          // ZOOM OUT
          _mapControlButton(
            Icons.remove,
            'Zoom out',
            () {
              final camera = mapController.camera;

              mapController.move(
                camera.center,
                (camera.zoom - 1)
                    .clamp(9.0, 19.0)
                    .toDouble(),
              );
            },
          ),

          _mapControlDivider(),

          // RESET ROTATION
          _mapControlButton(
            Icons.navigation,
            'Reset map direction',
            () {
              mapController.rotate(0.0);
            },
          ),

          _mapControlDivider(),

          // CURRENT LOCATION
          _mapControlButton(
            Icons.my_location,
            'My location',
            () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Current location will be added next.',
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _mapControlButton(
    IconData icon,
    String tooltip,
    VoidCallback onTap,
  ) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(7),
        child: SizedBox(
          width: 42,
          height: 38,
          child: Icon(
            icon,
            size: 21,
            color: Theme.of(context).brightness ==
                    Brightness.dark
                ? Colors.white
                : const Color(0xFF333333),
          ),
        ),
      ),
    );
  }

  Widget _mapControlDivider() {
    return Divider(
      height: 1,
      thickness: 1,
      color: Colors.grey.withOpacity(0.25),
    );
  }

  // --------------------------------------------------
  // DRAGGABLE CRIME REPORTS PANEL
  // --------------------------------------------------

  Widget _buildDraggablePanel(
    ScrollController controller,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(18),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 12,
          ),
        ],
      ),

      child: ListView(
        controller: controller,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),

        children: [
          // DRAG HANDLE
          GestureDetector(
            behavior: HitTestBehavior.opaque,

            onTap: () {
              if (!panelController.isAttached) return;

              final expanded =
                  panelController.size > 0.20;

              panelController.animateTo(
                expanded ? 0.09 : 0.70,
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
              );
            },

            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Center(
                child: Container(
                  width: 38,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(height: 8),

          // PANEL HEADING
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      selectedReportType == 'Civic issues'
                          ? 'Civic reports'
                          : 'Crime reports',
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),

                    Text(
                      '${filteredCrimes.length} illustrative records',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),

              _timeFilter(),
            ],
          ),

          const Divider(height: 24),

          // CRIME RECORDS
          if (filteredCrimes.isEmpty)
            const Padding(
              padding: EdgeInsets.all(20),
              child: Text(
                'No sample reports available.',
                textAlign: TextAlign.center,
              ),
            )
          else
            ...filteredCrimes.map(
              (crime) => Padding(
                padding: const EdgeInsets.only(bottom: 9),
                child: _crimeCard(crime),
              ),
            ),

          const Padding(
            padding: EdgeInsets.all(12),
            child: Text(
              'Illustrative data only.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 10,
                color: Colors.grey,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // DAY / NIGHT FILTER
  // --------------------------------------------------

  Widget _timeFilter() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _timeChip('Day', !isNight, () {
          setState(() {
            isNight = false;
          });
        }),

        const SizedBox(width: 5),

        _timeChip('Night', isNight, () {
          setState(() {
            isNight = true;
          });
        }),
      ],
    );
  }

  Widget _timeChip(
    String label,
    bool selected,
    VoidCallback onTap,
  ) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      showCheckmark: false,
      selectedColor: const Color(0xFF087F8C),
      backgroundColor:
          Theme.of(context).scaffoldBackgroundColor,

      labelStyle: TextStyle(
        color: selected
            ? Colors.white
            : Theme.of(context).textTheme.bodyMedium?.color,
        fontSize: 12,
        fontWeight: FontWeight.w600,
      ),

      side: BorderSide.none,

      padding: const EdgeInsets.symmetric(horizontal: 5),
    );
  }

  // --------------------------------------------------
  // CRIME CARD
  // --------------------------------------------------

  Widget _crimeCard(Map<String, dynamic> crime) {
    final Color crimeColor = crime['color'] as Color;

    return InkWell(
      borderRadius: BorderRadius.circular(12),

      onTap: () {
        showModalBottomSheet(
          context: context,
          showDragHandle: true,

          builder: (context) {
            return Padding(
              padding: const EdgeInsets.all(20),

              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  Text(
                    crime['title'],
                    style: Theme.of(context)
                        .textTheme
                        .titleLarge,
                  ),

                  const SizedBox(height: 12),

                  Text('Area: ${crime['area']}'),
                  Text('Location: ${crime['location']}'),
                  Text('Severity: ${crime['severity']}'),
                  Text('Date: ${crime['date']}'),

                  const SizedBox(height: 20),
                ],
              ),
            );
          },
        );
      },

      child: Container(
        padding: const EdgeInsets.all(12),

        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: crimeColor.withOpacity(0.25),
          ),
        ),

        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,

              decoration: BoxDecoration(
                color: crimeColor.withOpacity(0.12),
                borderRadius: BorderRadius.circular(10),
              ),

              child: Icon(
                crime['icon'],
                color: crimeColor,
              ),
            ),

            const SizedBox(width: 11),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  Text(
                    crime['title'],
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),

                  const SizedBox(height: 3),

                  Text(
                    crime['location'],
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),

                  const SizedBox(height: 3),

                  Text(
                    crime['area'],
                    style: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.copyWith(
                          color: Colors.grey,
                        ),
                  ),
                ],
              ),
            ),

            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 8,
                vertical: 5,
              ),

              decoration: BoxDecoration(
                color: crimeColor.withOpacity(0.12),
                borderRadius: BorderRadius.circular(20),
              ),

              child: Text(
                crime['severity'],
                style: TextStyle(
                  color: crimeColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 10,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --------------------------------------------------
  // HEADER BUTTON
  // --------------------------------------------------

  Widget _headerButton(
    IconData icon,
    VoidCallback onTap,
  ) {
    return Material(
      color: Theme.of(context).cardColor,
      shape: const CircleBorder(),
      elevation: 2,

      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,

        child: SizedBox(
          width: 42,
          height: 42,
          child: Icon(icon, size: 20),
        ),
      ),
    );
  }
}
