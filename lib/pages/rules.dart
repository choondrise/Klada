import 'package:flutter/material.dart';

class RulesPage extends StatefulWidget {
  const RulesPage({super.key});

  @override
  State<RulesPage> createState() => _RulesPageState();
}

class _RulesPageState extends State<RulesPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.red,
        foregroundColor: Colors.black,
        title: const Text("Pravila", style:TextStyle(color: Colors.black),),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: const [
          SizedBox(height: 16.0),
          Text(
            'Lorem ipsum dolor sit amet, consectetur adipiscing elit. '
            'Fusce ac bibendum sapien. Nullam eu est at elit mattis ullamcorper. '
            'Vestibulum semper, turpis nec posuere efficitur, elit justo varius justo, et varius ipsum augue sed dui. '
            'Vestibulum ante ipsum primis in faucibus orci luctus et ultrices posuere cubilia Curae; Sed fringilla, '
            'risus id tincidunt ultricies, odio velit sollicitudin justo, eu dapibus est libero et erat. Nulla facilisi. '
            'Phasellus auctor, massa ac cursus accumsan, ex ex condimentum lorem, eget iaculis eros ex ac ligula. '
            'Sed ac justo non sapien malesuada pellentesque. In hac habitasse platea dictumst. Sed rhoncus, tellus '
            'a convallis pellentesque, ipsum libero tristique est, at bibendum turpis nisl eget orci. '
            'Sed in tristique tortor. Suspendisse potenti. Integer at bibendum ante, id vulputate lectus. Suspendisse potenti.'
            'Lorem ipsum dolor sit amet, consectetur adipiscing elit. '
            'Fusce ac bibendum sapien. Nullam eu est at elit mattis ullamcorper. '
            'Vestibulum semper, turpis nec posuere efficitur, elit justo varius justo, et varius ipsum augue sed dui. '
            'Vestibulum ante ipsum primis in faucibus orci luctus et ultrices posuere cubilia Curae; Sed fringilla, '
            'risus id tincidunt ultricies, odio velit sollicitudin justo, eu dapibus est libero et erat. Nulla facilisi. '
            'Phasellus auctor, massa ac cursus accumsan, ex ex condimentum lorem, eget iaculis eros ex ac ligula. '
            'Sed ac justo non sapien malesuada pellentesque. In hac habitasse platea dictumst. Sed rhoncus, tellus '
            'a convallis pellentesque, ipsum libero tristique est, at bibendum turpis nisl eget orci. '
            'Sed in tristique tortor. Suspendisse potenti. Integer at bibendum ante, id vulputate lectus. Suspendisse potenti.',
            style: TextStyle(
              fontSize: 24.0,
            ),
          ),
        ],
      ),
    );
  }
}