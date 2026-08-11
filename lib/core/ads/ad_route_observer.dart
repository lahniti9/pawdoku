import 'package:flutter/material.dart';

/// Shared [RouteObserver] so banner ads dispose when their route is covered.
final class AdRouteObserver extends RouteObserver<PageRoute<dynamic>> {
  AdRouteObserver._();
  static final AdRouteObserver instance = AdRouteObserver._();
}
