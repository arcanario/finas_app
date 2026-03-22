.PHONY: test-expenses test-limits test-categories test-establishments test-incomes test-all

test-expenses:
	flutter test test/features/expenses/presentation/

test-limits:
	flutter test test/features/limits/presentation/

test-categories:
	flutter test test/features/categories/presentation/

test-establishments:
	flutter test test/features/establishments/presentation/

test-incomes:
	flutter test test/features/incomes/presentation/

test-all:
	flutter test
