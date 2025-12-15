import 'package:advanced_datatable/datatable.dart';
import 'package:datatables/other.dart';
import 'package:flutter/material.dart';
import 'data_table.dart'; // Import the generic data source and search logic

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: MyHomePage(title: 'Flutter Demo Home Page'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, this.title});
  final String? title;

  @override
  MyHomePageState createState() => MyHomePageState();
}

class MyHomePageState extends State<MyHomePage> {
  var rowsPerPage = AdvancedPaginatedDataTable.defaultRowsPerPage;
  final TextEditingController _searchController = TextEditingController();
  late final DynamicDataSource source;

  // Sample dynamic columns and data for different tables
  final List<Map<String, dynamic>> userData = List.generate(
    130,
    (index) => {
      'ID': index,
      'Name': 'User $index',
      'Age': 20 + (index % 30),
      'City': 'City ${index % 10}',
    },
  );

  final List<String> userColumns = ['ID', 'Name', 'Age', 'City'];

  @override
  void initState() {
    super.initState();
    // Initialize the data source with dynamic columns and data
    source = DynamicDataSource(
      columns: userColumns,
      data: userData,
      updateRowsPerPage: updateRowsPerPage,
    );
  }

  // Instance method to update rowsPerPage
  void updateRowsPerPage(int newRowsPerPage) {
    setState(() {
      rowsPerPage = newRowsPerPage;
    });
  }

  // Instance method to handle global search
  void onGlobalSearchChanged(String query) {
    source.updateGlobalSearchQuery(query);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title!),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Row(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: GestureDetector(
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) {
                            return const MyHomePage1(title: 'Second Page');
                          },
                        ),
                      );
                    },
                    child: const Text(
                      'Click Me',
                      style: TextStyle(
                        color: Colors.red,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            // Global Search Field
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: TextField(
                controller: _searchController,
                decoration: const InputDecoration(
                  labelText: 'Global Search',
                  border: OutlineInputBorder(),
                  suffixIcon: Icon(Icons.search),
                ),
                onChanged: onGlobalSearchChanged,
              ),
            ),
            // Column-specific search fields
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: userColumns.map((column) {
                return _buildColumnSearchField(column);
              }).toList(),
            ),
            // Display Table
            source.filteredData.isEmpty
                ? const Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Text(
                      'No data present',
                      style: TextStyle(fontSize: 18, color: Colors.grey),
                    ),
                  )
                : AdvancedPaginatedDataTable(
                    addEmptyRows: false,
                    source: source,
                    showFirstLastButtons: true,
                    rowsPerPage: rowsPerPage,
                    availableRowsPerPage: const [
                      1,
                      2,
                      3,
                      4,
                      5,
                      6,
                      7,
                      8,
                      9,
                      10,
                      20,
                      50
                    ],
                    onRowsPerPageChanged: (newRowsPerPage) {
                      if (newRowsPerPage != null) {
                        setState(() {
                          rowsPerPage = newRowsPerPage;
                        });
                      }
                    },
                    columns: userColumns.map((column) {
                      return DataColumn(
                        label: Row(
                          children: [
                            Text(column),
                          ],
                        ),
                        onSort: (columnIndex, ascending) {
                          // Trigger the sorting
                          source.sortData(column);
                        },
                      );
                    }).toList(),
                  ),
          ],
        ),
      ),
    );
  }

  Widget _buildColumnSearchField(String columnName) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4.0),
        child: TextField(
          decoration: InputDecoration(
            labelText: 'Search $columnName',
            border: const OutlineInputBorder(),
            suffixIcon: const Icon(Icons.search),
          ),
          onChanged: (query) {
            setState(() {
              source.updateSearchQueryForColumn(columnName, query);
            });
          },
        ),
      ),
    );
  }
}
