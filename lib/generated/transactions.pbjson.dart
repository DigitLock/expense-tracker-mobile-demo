// This is a generated file - do not edit.
//
// Generated from transactions.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports
// ignore_for_file: unused_import

import 'dart:convert' as $convert;
import 'dart:core' as $core;
import 'dart:typed_data' as $typed_data;

@$core.Deprecated('Use listTransactionsRequestDescriptor instead')
const ListTransactionsRequest$json = {
  '1': 'ListTransactionsRequest',
  '2': [
    {'1': 'type', '3': 1, '4': 1, '5': 9, '9': 0, '10': 'type', '17': true},
    {
      '1': 'account_id',
      '3': 2,
      '4': 1,
      '5': 9,
      '9': 1,
      '10': 'accountId',
      '17': true
    },
    {'1': 'month', '3': 3, '4': 1, '5': 9, '9': 2, '10': 'month', '17': true},
    {'1': 'page', '3': 4, '4': 1, '5': 5, '10': 'page'},
    {'1': 'per_page', '3': 5, '4': 1, '5': 5, '10': 'perPage'},
  ],
  '8': [
    {'1': '_type'},
    {'1': '_account_id'},
    {'1': '_month'},
  ],
};

/// Descriptor for `ListTransactionsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listTransactionsRequestDescriptor = $convert.base64Decode(
    'ChdMaXN0VHJhbnNhY3Rpb25zUmVxdWVzdBIXCgR0eXBlGAEgASgJSABSBHR5cGWIAQESIgoKYW'
    'Njb3VudF9pZBgCIAEoCUgBUglhY2NvdW50SWSIAQESGQoFbW9udGgYAyABKAlIAlIFbW9udGiI'
    'AQESEgoEcGFnZRgEIAEoBVIEcGFnZRIZCghwZXJfcGFnZRgFIAEoBVIHcGVyUGFnZUIHCgVfdH'
    'lwZUINCgtfYWNjb3VudF9pZEIICgZfbW9udGg=');

@$core.Deprecated('Use transactionDescriptor instead')
const Transaction$json = {
  '1': 'Transaction',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'type', '3': 2, '4': 1, '5': 9, '10': 'type'},
    {'1': 'amount', '3': 3, '4': 1, '5': 1, '10': 'amount'},
    {'1': 'currency', '3': 4, '4': 1, '5': 9, '10': 'currency'},
    {'1': 'amount_base', '3': 5, '4': 1, '5': 1, '10': 'amountBase'},
    {'1': 'base_currency', '3': 6, '4': 1, '5': 9, '10': 'baseCurrency'},
    {'1': 'account_id', '3': 7, '4': 1, '5': 9, '10': 'accountId'},
    {'1': 'category_id', '3': 8, '4': 1, '5': 9, '10': 'categoryId'},
    {'1': 'category_name', '3': 9, '4': 1, '5': 9, '10': 'categoryName'},
    {'1': 'description', '3': 10, '4': 1, '5': 9, '10': 'description'},
    {'1': 'date', '3': 11, '4': 1, '5': 9, '10': 'date'},
    {
      '1': 'created_at',
      '3': 12,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Timestamp',
      '10': 'createdAt'
    },
    {
      '1': 'updated_at',
      '3': 13,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Timestamp',
      '10': 'updatedAt'
    },
  ],
};

/// Descriptor for `Transaction`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List transactionDescriptor = $convert.base64Decode(
    'CgtUcmFuc2FjdGlvbhIOCgJpZBgBIAEoCVICaWQSEgoEdHlwZRgCIAEoCVIEdHlwZRIWCgZhbW'
    '91bnQYAyABKAFSBmFtb3VudBIaCghjdXJyZW5jeRgEIAEoCVIIY3VycmVuY3kSHwoLYW1vdW50'
    'X2Jhc2UYBSABKAFSCmFtb3VudEJhc2USIwoNYmFzZV9jdXJyZW5jeRgGIAEoCVIMYmFzZUN1cn'
    'JlbmN5Eh0KCmFjY291bnRfaWQYByABKAlSCWFjY291bnRJZBIfCgtjYXRlZ29yeV9pZBgIIAEo'
    'CVIKY2F0ZWdvcnlJZBIjCg1jYXRlZ29yeV9uYW1lGAkgASgJUgxjYXRlZ29yeU5hbWUSIAoLZG'
    'VzY3JpcHRpb24YCiABKAlSC2Rlc2NyaXB0aW9uEhIKBGRhdGUYCyABKAlSBGRhdGUSOQoKY3Jl'
    'YXRlZF9hdBgMIAEoCzIaLmdvb2dsZS5wcm90b2J1Zi5UaW1lc3RhbXBSCWNyZWF0ZWRBdBI5Cg'
    'p1cGRhdGVkX2F0GA0gASgLMhouZ29vZ2xlLnByb3RvYnVmLlRpbWVzdGFtcFIJdXBkYXRlZEF0');

@$core.Deprecated('Use listTransactionsResponseDescriptor instead')
const ListTransactionsResponse$json = {
  '1': 'ListTransactionsResponse',
  '2': [
    {
      '1': 'transactions',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.expense_tracker.v1.Transaction',
      '10': 'transactions'
    },
    {'1': 'page', '3': 2, '4': 1, '5': 5, '10': 'page'},
    {'1': 'per_page', '3': 3, '4': 1, '5': 5, '10': 'perPage'},
    {'1': 'total', '3': 4, '4': 1, '5': 5, '10': 'total'},
    {'1': 'total_pages', '3': 5, '4': 1, '5': 5, '10': 'totalPages'},
  ],
};

/// Descriptor for `ListTransactionsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listTransactionsResponseDescriptor = $convert.base64Decode(
    'ChhMaXN0VHJhbnNhY3Rpb25zUmVzcG9uc2USQwoMdHJhbnNhY3Rpb25zGAEgAygLMh8uZXhwZW'
    '5zZV90cmFja2VyLnYxLlRyYW5zYWN0aW9uUgx0cmFuc2FjdGlvbnMSEgoEcGFnZRgCIAEoBVIE'
    'cGFnZRIZCghwZXJfcGFnZRgDIAEoBVIHcGVyUGFnZRIUCgV0b3RhbBgEIAEoBVIFdG90YWwSHw'
    'oLdG90YWxfcGFnZXMYBSABKAVSCnRvdGFsUGFnZXM=');
