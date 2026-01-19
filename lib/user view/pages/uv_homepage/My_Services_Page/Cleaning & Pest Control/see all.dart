import 'package:flutter/material.dart';
import 'package:getmystreet/utilities/widgets/back_button_widget.dart';

import '../AC & Appliance Repair/see all page.dart';

class CleaningAndPestControlSeeAllPage extends StatefulWidget {
  const CleaningAndPestControlSeeAllPage({super.key});

  @override
  State<CleaningAndPestControlSeeAllPage> createState() =>
      _CleaningAndPestControlSeeAllPageState();
}

class _CleaningAndPestControlSeeAllPageState
    extends State<CleaningAndPestControlSeeAllPage> {

  final List<GridItemModel> CleaningItems = [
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

  ];

  final List<GridItemModel> pestControlItems = [
    GridItemModel(
      id: 'Cockroach, Ant & General Pest Control',
      name: 'Cockroach, Ant & General Pest Control',
      image: 'assets/Cleaning & Pest Control/Cockroach, Ant & General Pest Control.jpeg',
    ),
    GridItemModel(
      id: 'Termite Control',
      name: 'Termite Control',
      image: 'assets/Cleaning & Pest Control/Termite Control.jpeg',
    ),
    GridItemModel(
      id: 'Bed Bugs Control',
      name: 'Bed Bugs Control',
      image: 'assets/Cleaning & Pest Control/Bed Bugs Control.jpeg',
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
                      "Cleaning & Pest Control",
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
                      itemCount: CleaningItems.length,
                      gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2, // count = 3
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 2, // good for image + label
                      ),
                      itemBuilder: (context, index) {
                        final item = CleaningItems[index];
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
                      itemCount: pestControlItems.length,
                      gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2, // count = 3
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 2, // good for image + label
                      ),
                      itemBuilder: (context, index) {
                        final item = pestControlItems[index];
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
