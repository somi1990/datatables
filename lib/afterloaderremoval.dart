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
  late final UserDataSource source;

  @override
  void initState() {
    super.initState();
    // Initialize the data source and pass the updateRowsPerPage callback
    source = UserDataSource(updateRowsPerPage: updateRowsPerPage);
  }

  // Instance method to update rowsPerPage
  void updateRowsPerPage(int newRowsPerPage) {
    setState(() {
      rowsPerPage = newRowsPerPage;
    });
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
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  labelText: 'Search Users (global)',
                  border: OutlineInputBorder(),
                  suffixIcon: Icon(Icons.search),
                ),
                onChanged: (query) {
                  setState(() {
                    source.updateGlobalSearchQuery(query);
                  });
                },
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildColumnSearchField(
                    'ID', source.updateSearchQueryForColumn),
                _buildColumnSearchField(
                    'Name', source.updateSearchQueryForColumn),
                _buildColumnSearchField(
                    'Age', source.updateSearchQueryForColumn),
                _buildColumnSearchField(
                    'City', source.updateSearchQueryForColumn),
              ],
            ),
            // Show "No data present" if no rows in filteredData
            source.filteredData.isEmpty
                ? Padding(
                    padding: const EdgeInsets.all(16.0),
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
                    availableRowsPerPage: [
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
                    ], // Available page sizes
                    onRowsPerPageChanged: (newRowsPerPage) {
                      if (newRowsPerPage != null) {
                        setState(() {
                          rowsPerPage = newRowsPerPage;
                        });
                      }
                    },
                    columns: [
                      DataColumn(label: Text('ID')),
                      DataColumn(label: Text('Name')),
                      DataColumn(label: Text('Age')),
                      DataColumn(label: Text('City')),
                    ],
                  ),
          ],
        ),
      ),
    );
  }

  Widget _buildColumnSearchField(
      String columnName, Function(String, String) updateSearchQueryForColumn) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4.0),
        child: TextField(
          decoration: InputDecoration(
            labelText: 'Search $columnName',
            border: OutlineInputBorder(),
            suffixIcon: Icon(Icons.search),
          ),
          onChanged: (query) {
            setState(() {
              updateSearchQueryForColumn(columnName, query);
            });
          },
        ),
      ),
    );
  }
}

class User {
  final int id;
  final String name;
  final int age;
  final String city;

  User(this.id, this.name, this.age, this.city);
}

class UserDataSource extends AdvancedDataTableSource<User> {
  List<User> data = List<User>.generate(
    130,
    (index) => User(
      index,
      'User $index',
      20 + (index % 30), // Age between 20-50
      'City ${index % 10}', // Cycle through 10 cities
    ),
  );

  List<User> filteredData = [];
  String globalSearchQuery = '';
  Map<String, String> columnSearchQueries = {
    'ID': '',
    'Name': '',
    'Age': '',
    'City': '',
  };

  final Function(int) updateRowsPerPage;

  UserDataSource({required this.updateRowsPerPage});

  void updateGlobalSearchQuery(String query) {
    globalSearchQuery = query;
    _applyFilters();
  }

  void updateSearchQueryForColumn(String columnName, String query) {
    columnSearchQueries[columnName] = query;
    _applyFilters();
  }

  void _applyFilters() {
    filteredData = data.where((user) {
      final matchesGlobalQuery = globalSearchQuery.isEmpty ||
          user.name.toLowerCase().contains(globalSearchQuery.toLowerCase()) ||
          user.city.toLowerCase().contains(globalSearchQuery.toLowerCase()) ||
          user.id.toString().contains(globalSearchQuery) ||
          user.age.toString().contains(globalSearchQuery);

      final matchesIDQuery = columnSearchQueries['ID']!.isEmpty ||
          user.id.toString().contains(columnSearchQueries['ID']!);

      final matchesNameQuery = columnSearchQueries['Name']!.isEmpty ||
          user.name
              .toLowerCase()
              .contains(columnSearchQueries['Name']!.toLowerCase());

      final matchesAgeQuery = columnSearchQueries['Age']!.isEmpty ||
          user.age.toString().contains(columnSearchQueries['Age']!);

      final matchesCityQuery = columnSearchQueries['City']!.isEmpty ||
          user.city
              .toLowerCase()
              .contains(columnSearchQueries['City']!.toLowerCase());

      return matchesGlobalQuery &&
          matchesIDQuery &&
          matchesNameQuery &&
          matchesAgeQuery &&
          matchesCityQuery;
    }).toList();

    // Dynamically adjust the rowsPerPage based on filteredData length
    if (filteredData.length < 10) {
      // or whatever minimum value you need
      updateRowsPerPage(filteredData
          .length); // Update the rows per page based on the filtered data
    } else {
      updateRowsPerPage(10);
    }
    notifyListeners(); // Refresh the table with filtered data
  }

  @override
  DataRow? getRow(int index) {
    if (index >= filteredData.length) return null; // Handle out-of-range index
    final currentUser = filteredData[index];
    return DataRow(cells: [
      DataCell(Text(currentUser.id.toString())),
      DataCell(Text(currentUser.name)),
      DataCell(Text(currentUser.age.toString())),
      DataCell(Text(currentUser.city)),
    ]);
  }

  @override
  int get selectedRowCount => 0;

  @override
  Future<RemoteDataSourceDetails<User>> getNextPage(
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
