import 'package:flutter/material.dart';

class FutureDataBuilder<T> extends StatefulWidget {
  const FutureDataBuilder({
    super.key,
    required this.fetch,
    required this.builder,
    this.errorBuilder,
    this.loadingBuilder,
    this.keys = const [],
  });

  factory FutureDataBuilder.dataOrNull({
    Key? key,
    required Future<T> Function() fetch,
    required Widget Function(T? data) builder,
    Widget Function()? loadingBuilder,
  }) {
    return FutureDataBuilder(
      key: key,
      fetch: fetch,
      builder: builder,
      loadingBuilder: loadingBuilder ?? () => builder(null),
      errorBuilder: (error, stackTrace) {
        return builder(null);
      },
    );
  }

  static Future<void> refresh<T>(BuildContext context) async {
    final state = context.findAncestorStateOfType<FutureDataBuilderState<T>>();
    if (state != null) {
      await state.refresh();
    }
  }

  final List<Object> keys;
  final Future<T> Function() fetch;
  final Widget Function()? loadingBuilder;
  final Widget Function(T data) builder;
  final Widget Function(Object? error, StackTrace? stackTrace)? errorBuilder;

  @override
  State<FutureDataBuilder<T>> createState() => FutureDataBuilderState<T>();
}

class FutureDataBuilderState<T> extends State<FutureDataBuilder<T>> {
  Future<T?>? _future;

  Future<void> refresh() async {
    setState(() {
      _future = widget.fetch();
    });
  }

  @override
  void initState() {
    super.initState();
    _future = widget.fetch();
  }

  @override
  void didUpdateWidget(covariant FutureDataBuilder<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.keys != oldWidget.keys) {
      refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<T?>(
      future: _future,
      builder: (context, snapshot) {
        switch (snapshot.connectionState) {
          case ConnectionState.waiting:
            return widget.loadingBuilder?.call() ??
                const Center(child: CircularProgressIndicator());
          case ConnectionState.done:
            if (snapshot.hasError) {
              return widget.errorBuilder?.call(
                    snapshot.error,
                    snapshot.stackTrace,
                  ) ??
                  Center(child: Text(snapshot.error.toString()));
            }
            return widget.builder(snapshot.data as T);
          case ConnectionState.none:
          case ConnectionState.active:
            return const SizedBox.shrink();
        }
      },
    );
  }
}
