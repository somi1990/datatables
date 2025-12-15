import 'package:advanced_datatable/advanced_datatable_source.dart';
import 'package:flutter/material.dart';

class DynamicDataSource extends AdvancedDataTableSource {
  List<Map<String, dynamic>> data = [];
  List<Map<String, dynamic>> filteredData = [];
  String globalSearchQuery = '';
  Map<String, String> columnSearchQueries = {};
  Map<String, bool> columnSortDirections =
      {}; // False = ascending, True = descending

  final List<String> columns;
  final Function(int) updateRowsPerPage;

  DynamicDataSource({
    required this.columns,
    required this.data,
    required this.updateRowsPerPage,
  }) {
    filteredData = data;

    // Initialize the column search queries and sorting directions
    for (var column in columns) {
      columnSearchQueries[column] = '';
      columnSortDirections[column] =
          false; // False = ascending, True = descending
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
      final matchesGlobalQuery = globalSearchQuery.isEmpty ||
          columns.any((column) {
            var value = row[column]?.toString().toLowerCase();
            return value != null &&
                value.contains(globalSearchQuery.toLowerCase());
          });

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

  // Sort data based on the column and sort direction
  void sortData(String column) {
    bool isDescending = columnSortDirections[column]!;

    // Toggle sort direction for the next click
    columnSortDirections[column] = !isDescending;

    filteredData.sort((a, b) {
      Comparable valueA = a[column];
      Comparable valueB = b[column];

      // Compare in ascending or descending order
      if (isDescending) {
        return valueB.compareTo(valueA);
      } else {
        return valueA.compareTo(valueB);
      }
    });

    notifyListeners(); // Notify the table to update after sorting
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
