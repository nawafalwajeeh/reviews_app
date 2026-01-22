import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:reviews_app/localization/app_localizations.dart';
import 'package:reviews_app/utils/constants/sizes.dart' show AppSizes;

import '../../../../../common/widgets/place/place_card.dart';
import '../../../../../common/widgets/place/small_place_card.dart';
import '../../../../../common/widgets/place/horizontal_place_card.dart';
import '../../../../../utils/constants/enums.dart';
import '../../../models/place_model.dart';
import '../../../../../common/widgets/shimmers/big_card_shimmer.dart'
    show PlaceCardShimmer;
import '../../../../../data/repositories/authentication/authentication_repository.dart';
import '../../../controllers/place_controller.dart';
import '../edit_place.dart';

// --- NEW HELPER WIDGET ---
/// A stateless wrapper that executes a callback immediately after the first frame
/// is built, preventing 'setState during build' errors for initial data loading.
class StatelessInitWrapper extends StatelessWidget {
  const StatelessInitWrapper({
    super.key,
    required this.onInit,
    required this.child,
  });

  final VoidCallback onInit;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    // CRITICAL: Schedule the state-changing call for the next frame.
    // This allows the current build cycle to complete successfully.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      onInit();
    });
    return child;
  }
}
// -------------------------

class PlaceListTab extends StatelessWidget {
  PlaceListTab({super.key, required this.categoryId});

  final String categoryId;

  // Get the controller instance once
  final controller = PlaceController.instance;

  @override
  Widget build(BuildContext context) {
    return StatelessInitWrapper(
      // 1. We move the problematic call here.
      onInit: () {
        // controller.streamPlacesForCategory(categoryId); // Deprecated
        controller.fetchPlaces(categoryId: categoryId);
      },

      // 2. The child contains the reactive UI (Obx)
      child: Obx(() {
        // We use paginatedPlacesMap instead of getFilteredPlaces for now to ensure we see the list growing.
        // Wait, getFilteredPlaces uses categoryPlacesMap, and we update categoryPlacesMap in fetch/loadMore.
        // So getFilteredPlaces IS compatible.
        final categoryPlaces = controller.getFilteredPlaces(categoryId);
        final isFetching = controller.isFetchingMap[categoryId] ?? false;
        final hasMore = controller.hasMoreMap[categoryId] ?? true;

        final layoutType = controller.layoutType.value;

        // 1. HANDLE INITIAL LOADING STATE (If empty and fetching)
        if (isFetching && categoryPlaces.isEmpty) {
          return const Padding(
            padding: EdgeInsets.all(AppSizes.defaultSpace),
            child: PlaceCardShimmer(),
          );
        }

        // 2. HANDLE NO DATA FOUND STATE
        if (categoryPlaces.isEmpty && !isFetching) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(AppSizes.defaultSpace),
              child: Text(
                AppLocalizations.of(context).noPlacesFound,
                textAlign: TextAlign.center,
              ),
            ),
          );
        }

        // 3. DATA FOUND STATE (Success)
        // Wrap with NotificationListener for Infinite Scroll
        return NotificationListener<ScrollNotification>(
          onNotification: (ScrollNotification scrollInfo) {
            if (!isFetching &&
                hasMore &&
                scrollInfo.metrics.pixels >=
                    scrollInfo.metrics.maxScrollExtent * 0.9) {
              controller.loadMorePlaces(categoryId: categoryId);
            }
            return false;
          },
          child: RefreshIndicator(
            onRefresh: () async {
              await controller.fetchPlaces(categoryId: categoryId);
            },
            child: Column(
              children: [
                Expanded(
                  child: layoutType == PlaceLayoutType.list
                      ? _buildListView(context, categoryPlaces)
                      : layoutType == PlaceLayoutType.grid
                      ? _buildGridView(context, categoryPlaces)
                      : _buildHorizontalView(context, categoryPlaces),
                ),
                // Bottom Loader
                if (isFetching && categoryPlaces.isNotEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16.0),
                    child: Center(child: CircularProgressIndicator()),
                  ),
              ],
            ),
          ),
        );
      }),
    );
  }

  Widget _buildListView(BuildContext context, List<PlaceModel> categoryPlaces) {
    return CustomScrollView(
      key: const PageStorageKey('list_view'),
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverOverlapInjector(
          handle: NestedScrollView.sliverOverlapAbsorberHandleFor(context),
        ),
        SliverPadding(
          padding: const EdgeInsets.all(AppSizes.defaultSpace),
          sliver: AnimationLimiter(
            child: SliverList(
              delegate: SliverChildBuilderDelegate((context, index) {
                final place = categoryPlaces[index];
                bool isCreator =
                    (place.userId ==
                    AuthenticationRepository.instance.getUserID);
                return AnimationConfiguration.staggeredList(
                  position: index,
                  duration: const Duration(milliseconds: 375),
                  child: SlideAnimation(
                    verticalOffset: 50.0,
                    child: FadeInAnimation(
                      child: Padding(
                        padding: const EdgeInsets.only(
                          bottom: AppSizes.spaceBtwSections,
                        ),
                        child: PlaceCard(
                          place: place,
                          heroTag: 'tab_${categoryId}_list_${place.id}',
                          showEditOptions: isCreator,
                          onEdit: () {
                            if (isCreator) {
                              controller.initializeEditForm(place);
                              Get.to(() => EditPlaceScreen(place: place));
                            }
                          },
                          onDelete: () {
                            if (isCreator) {
                              controller.deletePlaceWithConfirmation(place);
                            }
                          },
                        ),
                      ),
                    ),
                  ),
                );
              }, childCount: categoryPlaces.length),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildGridView(BuildContext context, List<PlaceModel> categoryPlaces) {
    return CustomScrollView(
      key: const PageStorageKey('grid_view'),
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverOverlapInjector(
          handle: NestedScrollView.sliverOverlapAbsorberHandleFor(context),
        ),
        SliverPadding(
          padding: const EdgeInsets.all(AppSizes.defaultSpace),
          sliver: AnimationLimiter(
            child: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisExtent: 260,
                mainAxisSpacing: AppSizes.gridViewSpacing,
                crossAxisSpacing: AppSizes.gridViewSpacing,
              ),
              delegate: SliverChildBuilderDelegate((context, index) {
                final place = categoryPlaces[index];
                return AnimationConfiguration.staggeredGrid(
                  position: index,
                  duration: const Duration(milliseconds: 375),
                  columnCount: 2,
                  child: ScaleAnimation(
                    child: FadeInAnimation(
                      child: SmallPlaceCard(
                        place: place,
                        heroTag: 'tab_${categoryId}_grid_${place.id}',
                      ),
                    ),
                  ),
                );
              }, childCount: categoryPlaces.length),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHorizontalView(
    BuildContext context,
    List<PlaceModel> categoryPlaces,
  ) {
    return CustomScrollView(
      key: const PageStorageKey('horizontal_view'),
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverOverlapInjector(
          handle: NestedScrollView.sliverOverlapAbsorberHandleFor(context),
        ),
        SliverPadding(
          padding: const EdgeInsets.all(AppSizes.defaultSpace),
          sliver: SliverToBoxAdapter(
            child: SizedBox(
              height: 180,
              child: AnimationLimiter(
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: categoryPlaces.length,
                  separatorBuilder: (_, __) =>
                      const SizedBox(width: AppSizes.spaceBtwItems),
                  itemBuilder: (context, index) {
                    final place = categoryPlaces[index];
                    bool isCreator =
                        (place.userId ==
                        AuthenticationRepository.instance.getUserID);
                    return AnimationConfiguration.staggeredList(
                      position: index,
                      duration: const Duration(milliseconds: 375),
                      child: SlideAnimation(
                        horizontalOffset: 50.0,
                        child: FadeInAnimation(
                          child: HorizontalPlaceCard(
                            place: place,
                            heroTag: 'tab_${categoryId}_horiz_${place.id}',
                            showEditOptions: isCreator,
                            onEdit: () {
                              if (isCreator) {
                                controller.initializeEditForm(place);
                                Get.to(() => EditPlaceScreen(place: place));
                              }
                            },
                            onDelete: () {
                              if (isCreator) {
                                controller.deletePlaceWithConfirmation(place);
                              }
                            },
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
