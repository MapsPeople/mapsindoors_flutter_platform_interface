import 'dart:async';

import 'package:flutter/services.dart';
// Flutter 3.47 deprecated the framework's Material library in favour of the material_ui package, which itself needs Flutter 3.47. This plugin supports Flutter 3.22, so it keeps the framework's copy until the minimum Flutter version is raised.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'dart:convert';
import 'dart:math';
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

part 'directionsrenderer_platform_interface.dart';
part 'directionsservice_platform_interface.dart';
part 'display_rule_platform_interface.dart';
part 'mapcontrol_platform_interface.dart';
part 'mapsindoors_platform_interface.dart';
part 'util_platform_interface.dart';
part 'location_platform_interface.dart';
part 'datasetcache_platform_interface.dart';

part 'src/directionsrenderer_method_channel.dart';
part 'src/directionsservice_method_channel.dart';
part 'src/display_rule_method_channel.dart';
part 'src/mapcontrol_method_channel.dart';
part 'src/mapsindoors_method_channel.dart';
part 'src/plugin_version.dart';
part 'src/util_method_channel.dart';
part 'src/location_method_channel.dart';
part 'src/datasetcache_method_channel.dart';

part 'src/util.dart';

part 'models/geometries/mp_geometry.dart';
part 'models/geometries/mp_bounds.dart';
part 'models/geometries/mp_point.dart';
part 'models/geometries/mp_polygon.dart';
part 'models/geometries/mp_multi_polygon.dart';

part 'models/entities/mp_entity.dart';
part 'models/entities/mp_venue.dart';
part 'models/entities/mp_building.dart';
part 'models/entities/mp_floor.dart';
part 'models/entities/mp_location.dart';

part 'models/enums/mp_collision_handling.dart';
part 'models/enums/mp_location_property_names.dart';
part 'models/enums/mp_location_type.dart';
part 'models/enums/mp_solution_display_rule.dart';
part 'models/enums/mp_camera_event.dart';
part 'models/enums/mp_camera_view_fit_mode.dart';
part 'models/enums/live_data_domain_types.dart';
part 'models/enums/mp_highway.dart';
part 'models/enums/mp_feature_type.dart';
part 'models/enums/mp_badge_position.dart';
part 'models/enums/mp_label_type.dart';
part 'models/enums/mp_icon_placement.dart';
part 'models/enums/mp_venue_status.dart';
part 'models/enums/mp_selection_mode.dart';
part 'models/enums/mp_label_position.dart';
part 'models/enums/mp_stroke_style.dart';
part 'models/enums/mp_route_animation_type.dart';
part 'models/enums/mp_dataset_caching_scope.dart';

part 'models/listeners/mp_camera_event_listener.dart';
part 'models/listeners/on_building_found_at_camera_target_listener.dart';
part 'models/listeners/on_floor_selection_changed_listener.dart';
part 'models/listeners/on_floor_update_listener.dart';
part 'models/listeners/on_location_selected_listener.dart';
part 'models/listeners/on_map_click_listener.dart';
part 'models/listeners/on_mapsindoors_ready_listener.dart';
part 'models/listeners/on_marker_click_listener.dart';
part 'models/listeners/on_marker_info_window_click_listener.dart';
part 'models/listeners/on_venue_found_at_camera_target_listener.dart';
part 'models/listeners/on_position_update_listener.dart';
part 'models/listeners/on_leg_selected_listener.dart';
part 'models/listeners/on_live_location_update_listener.dart';
part 'models/listeners/on_map_ready_listener.dart';
part 'models/listeners/mp_venue_status_listener.dart';
part 'models/listeners/on_base_map_cache_progress_listener.dart';

part 'models/routing/mp_route.dart';
part 'models/routing/mp_route_leg.dart';
part 'models/routing/mp_route_step.dart';
part 'models/routing/mp_route_coordinate.dart';
part 'models/routing/mp_route_property.dart';
part 'models/routing/mp_route_stop_icon_config_interface.dart';
part 'models/routing/mp_route_stop_icon_config.dart';

part 'models/mp_display_rule.dart';
part 'models/mp_error.dart';
part 'models/mp_filter.dart';
part 'models/mp_query.dart';
part 'models/mp_floor_selector_interface.dart';
part 'models/mp_map_behavior.dart';
part 'models/mp_position_provider_interface.dart';
part 'models/mp_position_result_interface.dart';
part 'models/mp_building_info.dart';
part 'models/mp_venue_info.dart';
part 'models/mp_property_data.dart';
part 'models/mp_solution.dart';
part 'models/mp_solution_config.dart';
part 'models/mp_settings_3d.dart';
part 'models/mp_category.dart';
part 'models/mp_data_field.dart';
part 'models/mp_geocode_result.dart';
part 'models/mp_user_role.dart';
part 'models/mp_icon_size.dart';
part 'models/mp_map_style.dart';
part 'models/mp_route_result.dart';
part 'models/mp_location_settings.dart';
part 'models/mp_label_graphic.dart';
part 'models/mp_poi_type.dart';
part 'models/mp_directions_renderer_options.dart';
part 'models/mp_mapbox_style_source.dart';

part 'models/map/mp_camera_update.dart';
part 'models/map/mp_camera_position.dart';

part 'models/collections/mp_collection.dart';
part 'models/collections/mp_building_collection.dart';
part 'models/collections/mp_category_collection.dart';
part 'models/collections/mp_user_role_collection.dart';
part 'models/collections/mp_venue_collection.dart';

part 'models/details/mp_additional_detail.dart';
part 'models/details/mp_opening_hours.dart';
part 'models/details/mp_daily_opening_hours.dart';
part 'models/details/mp_weekly_opening_hours.dart';
part 'models/details/mp_detail_type.dart';
