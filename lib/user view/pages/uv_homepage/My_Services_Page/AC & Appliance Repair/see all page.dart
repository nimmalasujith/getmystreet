import 'package:flutter/material.dart';
import 'package:getmystreet/utilities/widgets/back_button_widget.dart';

class ACAndApplianceRepairSeeAllPage extends StatefulWidget {
  const ACAndApplianceRepairSeeAllPage({super.key});

  @override
  State<ACAndApplianceRepairSeeAllPage> createState() =>
      _ACAndApplianceRepairSeeAllPageState();
}

class _ACAndApplianceRepairSeeAllPageState
    extends State<ACAndApplianceRepairSeeAllPage> {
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
      id: 'ac cooler',
      name: 'AC Cooler',
      image: 'assets/ac & appliance repair/ac cooler.jpeg',
    ),
    GridItemModel(
      id: 'geyser',
      name: 'Geyser',
      image: 'assets/ac & appliance repair/geyser.jpeg',
    ),
  ];

  final List<GridItemModel> kitchenItems = [
    GridItemModel(
      id: 'water purifier repair',
      name: 'Water Purifier Repair',
      image: 'assets/ac & appliance repair/water purifier repair.jpeg',
    ),
    GridItemModel(
      id: 'refrigerator',
      name: 'Refrigerator',
      image: 'assets/ac & appliance repair/refrigerator.jpeg',
    ),
    GridItemModel(
      id: 'stove',
      name: 'Stove',
      image: 'assets/ac & appliance repair/stove.jpeg',
    ),
    GridItemModel(
      id: 'microwave',
      name: 'Microwave',
      image: 'assets/ac & appliance repair/microwave.jpeg',
    ),
    GridItemModel(
      id: 'chimney',
      name: 'Chimney',
      image: 'assets/ac & appliance repair/chimney.jpeg',
    ),

  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              backButton(),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 12.0, vertical: 5),
                child: Row(
                  children: [
                    Text(
                      "AC & Appliance Repair",
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    Spacer(),
                  ],
                ),
              ),
              Container(
                margin: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.blueGrey),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(10.0),
                      child: Text("Home appliances", style: TextStyle()),
                    ),
                    GridView.builder(
                      physics: NeverScrollableScrollPhysics(),
                      shrinkWrap: true,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      itemCount: gridItems.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2, // count = 3
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            childAspectRatio: 2, // good for image + label
                          ),
                      itemBuilder: (context, index) {
                        final item = gridItems[index];
                        return _GridItemCard(item);
                      },
                    ),
                  ],
                ),
              ),
              Container(
                margin: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.blueGrey),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(10.0),
                      child: Text("Kitchen appliances", style: TextStyle()),
                    ),
                    GridView.builder(
                      physics: NeverScrollableScrollPhysics(),

                      shrinkWrap: true,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      itemCount: kitchenItems.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2, // count = 3
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            childAspectRatio: 2, // good for image + label
                          ),
                      itemBuilder: (context, index) {
                        final item = kitchenItems[index];
                        return _GridItemCard(item);
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class GridItemModel {
  final String id;
  final String name;
  final String image; // image url or asset path

  GridItemModel({required this.id, required this.name, required this.image});
}

class _GridItemCard extends StatelessWidget {
  final GridItemModel item;

  const _GridItemCard(this.item, {super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(
          height: 80,
          width: 80,

          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.asset(
              item.image,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          ),
        ),

        Expanded(
          child: Text(
            item.name,
            textAlign: TextAlign.center,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}
