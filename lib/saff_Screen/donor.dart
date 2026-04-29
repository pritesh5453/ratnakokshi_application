import 'package:flutter/material.dart';
import '../models/model_donor.dart';
import '../services/donor_service.dart';
import 'donor_personal_list.dart';

class DonorListPage extends StatefulWidget {
  const DonorListPage({super.key});

  @override
  State<DonorListPage> createState() => _DonorListPageState();
}

class _DonorListPageState extends State<DonorListPage> {
  String selectedFilter = "All Donors";

  final List<String> filters = ["All Donors", "Due Amount", "Fully Paid"];

  List<DonorModel> donorList = [];
  List<DonorModel> filteredList = [];

  bool isLoading = true;
  String searchText = "";

  @override
  void initState() {
    super.initState();
    loadDonors();
  }

  void loadDonors() async {
    try {
      final data = await DonorService.fetchDonors();

      setState(() {
        donorList = data;
        filteredList = data;
        isLoading = false;
      });
    } catch (e) {
      print("ERROR 👉 $e");
      setState(() {
        isLoading = false;
      });
    }
  }

  void applyFilter() {
    List<DonorModel> temp = donorList;

    /// 🔍 Search
    if (searchText.isNotEmpty) {
      temp = temp
          .where((d) => d.name.toLowerCase().contains(searchText.toLowerCase()))
          .toList();
    }

    /// 🔥 Filter
    if (selectedFilter == "Due Amount") {
      temp = temp.where((d) => d.due > 0).toList();
    } else if (selectedFilter == "Fully Paid") {
      temp = temp.where((d) => d.due == 0).toList();
    }

    setState(() {
      filteredList = temp;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),

      /// 🔥 APPBAR WITH ADD BUTTON
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          "Donor List",
          style: TextStyle(
            color: Color(0xFF2C3E50),
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.all(10),
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const AddDonorFormPage(),
                  ),
                );

                loadDonors(); // 🔄 refresh after add
              },
              icon: const Icon(Icons.add),
              label: const Text("Add Donor"),
            ),
          ),
        ],
      ),

      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            /// 🔍 SEARCH + FILTER
            Row(
              children: [
                Expanded(
                  child: TextField(
                    onChanged: (value) {
                      searchText = value;
                      applyFilter();
                    },
                    decoration: InputDecoration(
                      hintText: "Search donor...",
                      prefixIcon: const Icon(Icons.search),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),

                const SizedBox(width: 10),

                // PopupMenuButton<String>(
                //   onSelected: (value) {
                //     selectedFilter = value;
                //     applyFilter();
                //   },
                //   itemBuilder: (context) => filters.map((e) {
                //     return PopupMenuItem(value: e, child: Text(e));
                //   }).toList(),
                //   child: Container(
                //     padding: const EdgeInsets.symmetric(
                //       horizontal: 14,
                //       vertical: 10,
                //     ),
                //     decoration: BoxDecoration(
                //       border: Border.all(color: Colors.amber),
                //       borderRadius: BorderRadius.circular(10),
                //       color: Colors.white,
                //     ),
                //     child: Row(
                //       children: [
                //         Text(selectedFilter),
                //         const Icon(Icons.keyboard_arrow_down),
                //       ],
                //     ),
                //   ),
                // ),
              ],
            ),

            const SizedBox(height: 15),

            /// 📊 TABLE
            Expanded(
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : filteredList.isEmpty
                  ? const Center(child: Text("No donors found"))
                  : SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: SizedBox(
                        width: 900,
                        child: Column(
                          children: [
                            /// HEADER
                            Container(
                              padding: const EdgeInsets.all(10),
                              color: Colors.black87,
                              child: Row(
                                children: const [
                                  Expanded(
                                    child: Text(
                                      "SR",
                                      style: TextStyle(color: Colors.white),
                                    ),
                                  ),
                                  Expanded(
                                    flex: 2,
                                    child: Text(
                                      "NAME",
                                      style: TextStyle(color: Colors.white),
                                    ),
                                  ),
                                  Expanded(
                                    flex: 2,
                                    child: Text(
                                      "CONTACT",
                                      style: TextStyle(color: Colors.white),
                                    ),
                                  ),
                                  Expanded(
                                    flex: 3,
                                    child: Text(
                                      "EMAIL",
                                      style: TextStyle(color: Colors.white),
                                    ),
                                  ),
                                  Expanded(
                                    child: Text(
                                      "TOTAL",
                                      style: TextStyle(color: Colors.white),
                                    ),
                                  ),
                                  Expanded(
                                    child: Text(
                                      "DUE",
                                      style: TextStyle(color: Colors.white),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            /// LIST
                            Expanded(
                              child: ListView.builder(
                                itemCount: filteredList.length,
                                itemBuilder: (context, index) {
                                  final donor = filteredList[index];

                                  return Container(
                                    padding: const EdgeInsets.all(10),
                                    margin: const EdgeInsets.symmetric(
                                      vertical: 5,
                                    ),
                                    color: Colors.white,
                                    child: Row(
                                      children: [
                                        Expanded(child: Text("${index + 1}")),

                                        Expanded(
                                          flex: 2,
                                          child: Text(
                                            donor.name,
                                            overflow: TextOverflow.ellipsis,
                                            maxLines: 1,
                                          ),
                                        ),

                                        Expanded(
                                          flex: 2,
                                          child: Text(
                                            donor.contact,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),

                                        Expanded(
                                          flex: 3,
                                          child: Tooltip(
                                            message: donor.email,
                                            child: Text(
                                              donor.email,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ),

                                        Expanded(
                                          child: Text(
                                            "₹${donor.total}",
                                            style: const TextStyle(
                                              color: Colors.green,
                                            ),
                                          ),
                                        ),

                                        Expanded(
                                          child: Text(
                                            "₹${donor.due}",
                                            style: const TextStyle(
                                              color: Colors.red,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
