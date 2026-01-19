import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'AC & Appliance Repair/see all page.dart';
import 'Cleaning & Pest Control/see all.dart';

class MyServicesPage extends StatefulWidget {
  const MyServicesPage({super.key});

  @override
  State<MyServicesPage> createState() => _MyServicesPageState();
}

class _MyServicesPageState extends State<MyServicesPage> {
  final List<GridItemModel> gridItems = [
    GridItemModel(
      id: 'ac',
      name: 'AC',
      image: 'assets/ac & appliance repair/ac_logo.jpeg',
    ),
    GridItemModel(
      id: 'washing machine',
      name: 'Washing Machine',
      image: 'assets/ac & appliance repair/washing machine.jpeg',
    ),
    GridItemModel(
      id: 'water purifier repair',
      name: 'Water Purifier Repair',
      image: 'assets/ac & appliance repair/water purifier repair.jpeg',
    ),
    GridItemModel(
      id: 'television',
      name: 'Television',
      image: 'assets/ac & appliance repair/television.jpeg',
    ),
    GridItemModel(
      id: 'laptop',
      name: 'Laptop',
      image: 'assets/ac & appliance repair/laptop.jpeg',
    ),
    GridItemModel(
      id: 'chimney',
      name: 'Chimney',
      image: 'assets/ac & appliance repair/chimney.jpeg',
    ),
    GridItemModel(
      id: 'ac cooler',
      name: 'AC Cooler',
      image: 'assets/ac & appliance repair/ac cooler.jpeg',
    ),
    GridItemModel(
      id: 'stove',
      name: 'Stove',
      image: 'assets/ac & appliance repair/stove.jpeg',
    ),
  ];
  final List<GridItemModel> cleaningAndPestControlItems = [
    GridItemModel(
      id: 'Full Home: Move-in Cleaning',
      name: 'Full Home: Move-in Cleaning',
      image: 'assets/Cleaning & Pest Control/Full Home: Move-in Cleaning.jpeg',
    ),
    GridItemModel(
      id: 'Sofa & Carpet Cleaning',
      name: 'Sofa & Carpet Cleaning',
      image: 'assets/Cleaning & Pest Control/Sofa & Carpet Cleaning.jpeg',
    ),
    GridItemModel(
      id: 'Cockroach, Ant & General Pest Control',
      name: 'Cockroach, Ant & General Pest Control',
      image: 'assets/Cleaning & Pest Control/Cockroach, Ant & General Pest Control.jpeg',
    ),
    GridItemModel(
      id: 'bathroom cleaning',
      name: 'Bathroom Cleaning',
      image: 'assets/Cleaning & Pest Control/bathroom cleaning.jpeg',
    ),
    GridItemModel(
      id: 'Kitchen Cleaning',
      name: 'Kitchen Cleaning',
      image: 'assets/Cleaning & Pest Control/Kitchen Cleaning.jpeg',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 12.0, vertical: 5),
          child: Row(
            children: [
              Text(
                "AC & Appliance Repair",
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              Spacer(),
              InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ACAndApplianceRepairSeeAllPage(),
                    ),
                  );
                },
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.blueGrey.shade500),
                  ),
                  child: Text(
                    "see all",
                    style: TextStyle(fontWeight: FontWeight.w400, height: 0),
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 150,
          child: ListView.builder(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            scrollDirection: Axis.horizontal,
            shrinkWrap: true,
            itemCount: gridItems.length,
            itemBuilder: (context, int index) {
              final a = gridItems[index];
              return Column(
                children: [
                  Expanded(
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: ClipRRect(
                        borderRadius: BorderRadiusGeometry.circular(20),
                        child: Image.asset(a.image),
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 38,
                    width: 100,
                    child: Text(
                      a.name,
                      style: TextStyle(fontSize: 10, height: 0),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 12.0, vertical: 5),
          child: Row(
            children: [
              Text(
                "Cleaning & Pest Control",
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              Spacer(),
              InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => CleaningAndPestControlSeeAllPage(),
                    ),
                  );
                },
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.blueGrey.shade500),
                  ),
                  child: Text(
                    "see all",
                    style: TextStyle(fontWeight: FontWeight.w400, height: 0),
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 150,
          child: ListView.builder(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            scrollDirection: Axis.horizontal,
            shrinkWrap: true,
            itemCount: cleaningAndPestControlItems.length,
            itemBuilder: (context, int index) {
              final a = cleaningAndPestControlItems[index];
              return Column(
                children: [
                  Expanded(
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: ClipRRect(
                        borderRadius: BorderRadiusGeometry.circular(20),
                        child: Image.asset(a.image),
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 38,
                    width: 100,
                    child: Text(
                      a.name,
                      style: TextStyle(fontSize: 10, height: 0),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}
