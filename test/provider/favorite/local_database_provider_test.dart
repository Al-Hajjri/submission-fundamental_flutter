import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:restogo/data/local/local_database_service.dart';
import 'package:restogo/data/model/restaurant.dart';
import 'package:restogo/provider/favorite/local_database_provider.dart';

class MockLocalDatabaseService extends Mock implements LocalDatabaseService {}

void main() {
  late LocalDatabaseProvider provider;
  late MockLocalDatabaseService mockService;

  setUp(() {
    mockService = MockLocalDatabaseService();
    provider = LocalDatabaseProvider(mockService);
  });

  test('saveRestaurant - success', () async {
    final restaurant = Restaurant(
      id: '2',
      name: 'Restoran A',
      description: 'This is another test restaurant',
      pictureId: 'pic2',
      city: 'City B',
      rating: 4.0,
    );
    when(() => mockService.insertItem(restaurant)).thenAnswer((_) async => 1);
    await provider.saveRestaurant(restaurant);
    expect(provider.message, equals('Your data is saved'));
    verify(() => mockService.insertItem(restaurant)).called(1);
  });

  test('saveRestaurant - failed', () async {
    final restaurant = Restaurant(
      id: '2',
      name: 'Restoran B',
      description: 'This is another test restaurant',
      pictureId: 'pic2',
      city: 'City B',
      rating: 4.0,
    );
    when(() => mockService.insertItem(restaurant)).thenAnswer((_) async => 0);

    await provider.saveRestaurant(restaurant);

    expect(provider.message, equals('Failed to save your data'));
  });

  test('loadAllRestaurant - success', () async {
    final restaurantList = [
      Restaurant(
        id: '2',
        name: 'Restoran B',
        description: 'This is another test restaurant',
        pictureId: 'pic2',
        city: 'City B',
        rating: 4.0,
      ),
    ];
    when(
      () => mockService.getAllItems(),
    ).thenAnswer((_) async => restaurantList);

    await provider.loadAllRestaurant();

    expect(provider.message, equals('All of your data is loaded'));
    expect(provider.restaurantList, equals(restaurantList));
    expect(provider.restaurant, isNull);
  });
  test('loadAllRestaurant - failed', () async {
    when(() => mockService.getAllItems()).thenThrow(Exception('Error'));

    await provider.loadAllRestaurant();

    expect(provider.message, equals('Failed to load your all data'));
    expect(provider.restaurantList, isNull);
  });

  test('loadRestaurantById - succes', () async {
    final restaurant = Restaurant(
      id: '2',
      name: 'Restoran B',
      description: 'This is another test restaurant',
      pictureId: 'pic2',
      city: 'City B',
      rating: 4.0,
    );

    when(
      () => mockService.getItemById('2'),
    ).thenAnswer((_) async => restaurant);

    await provider.loadRestaurantById('2');

    expect(provider.message, equals('Your data is loaded'));
    expect(provider.restaurant, equals(restaurant));
  });

  test('loadRestaurantById - failed', () async {
    when(() => mockService.getItemById('2')).thenThrow(Exception('Error'));

    await provider.loadRestaurantById('2');

    expect(provider.message, equals('Failed to load your data'));
    expect(provider.restaurant, isNull);
  });

  test('removeRestaurantById - success', () async {
    when(() => mockService.removeItem('2')).thenAnswer((_) async => 1);

    await provider.removeRestaurantById('2');

    expect(provider.message, equals('Your data is removed'));
  });

  test('removeRestaurantById - failed', () async {
    when(() => mockService.removeItem('2')).thenThrow(Exception('Error'));

    await provider.removeRestaurantById('2');

    expect(provider.message, equals('Failed to remove your data'));
  });
}
