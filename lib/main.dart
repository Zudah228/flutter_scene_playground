import 'package:flutter/material.dart';
import 'package:flutter_scene/scene.dart';
import 'package:vector_math/vector_math.dart' as vm;

import 'components/future_data_builder.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(home: HomePage());
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final Scene scene = Scene();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureDataBuilder(
        fetch: () async {
          await Scene.initializeStaticResources().then((_) {
            scene.add(
              Node(
                mesh: Mesh(
                  CuboidGeometry(vm.Vector3(1, 1, 1)),
                  PhysicallyBasedMaterial(),
                ),
              ),
            );
          });
        },
        builder: (data) => SceneView(
          scene,
          camera: PerspectiveCamera(position: vm.Vector3(2, 2, -4)),
        ),
      ),
    );
  }
}
