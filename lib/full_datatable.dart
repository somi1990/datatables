import 'package:advanced_datatable/advanced_datatable_source.dart';
import 'package:advanced_datatable/datatable.dart';
import 'package:flutter/material.dart';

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
  MyHomePage({Key? key, this.title}) : super(key: key);
  final String? title;

  @override
  _MyHomePageState createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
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
            // Global Search Field
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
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
                    columns: userColumns
                        .map((column) => DataColumn(label: Text(column)))
                        .toList(),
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

class DynamicDataSource extends AdvancedDataTableSource {
  List<Map<String, dynamic>> data = [];
  List<Map<String, dynamic>> filteredData = [];
  String globalSearchQuery = '';
  Map<String, String> columnSearchQueries = {};

  final List<String> columns;
  final Function(int) updateRowsPerPage;

  DynamicDataSource({
    required this.columns,
    required this.data,
    required this.updateRowsPerPage,
  }) {
    filteredData = data;
    // Initialize the column search queries with empty strings
    for (var column in columns) {
      columnSearchQueries[column] = '';
    }
  }

  // Update global search query
  void updateGlobalSearchQuery(String query) {
    globalSearchQuery = query;
    _applyFilters();
  }

  // Update search query for individual column
  void updateSearchQueryForColumn(String columnName, String query) {
    columnSearchQueries[columnName] = query;
    _applyFilters();
  }

  // Apply filters based on search queries
  void _applyFilters() {
    filteredData = data.where((row) {
      // Check global search query
      final matchesGlobalQuery = globalSearchQuery.isEmpty ||
          columns.any((column) {
            var value = row[column]?.toString().toLowerCase();
            return value != null &&
                value.contains(globalSearchQuery.toLowerCase());
          });

      // Check column-specific search queries
      bool matchesAllColumns = true;
      for (var column in columns) {
        if (columnSearchQueries[column]!.isNotEmpty) {
          var value = row[column]?.toString().toLowerCase();
          if (value == null ||
              !value.contains(columnSearchQueries[column]!.toLowerCase())) {
            matchesAllColumns = false;
            break;
          }
        }
      }

      return matchesGlobalQuery && matchesAllColumns;
    }).toList();

    // Dynamically adjust the rows per page based on filtered data length
    if (filteredData.length < 10) {
      updateRowsPerPage(filteredData.length);
    } else {
      updateRowsPerPage(10);
    }

    notifyListeners(); // Refresh the table with filtered data
  }

  @override
  DataRow? getRow(int index) {
    if (index >= filteredData.length) return null; // Handle out-of-range index
    final currentRow = filteredData[index];
    return DataRow(
      cells: columns.map((column) {
        return DataCell(Text(currentRow[column].toString()));
      }).toList(),
    );
  }

  @override
  int get selectedRowCount => 0;

  @override
  Future<RemoteDataSourceDetails> getNextPage(
      NextPageRequest pageRequest) async {
    final totalItems = filteredData.length;

    if (pageRequest.offset >= totalItems) {
      return RemoteDataSourceDetails(totalItems, []); // No more data to load
    }

    final itemsOnPage = filteredData
        .skip(pageRequest.offset)
        .take(pageRequest.pageSize)
        .toList();

    return RemoteDataSourceDetails(totalItems, itemsOnPage);
  }
}

class User {
  final int id;
  final String name;
  final int age;
  final String city;

  User(this.id, this.name, this.age, this.city);
}
