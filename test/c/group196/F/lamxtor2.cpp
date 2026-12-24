struct S { S() { auto g = [] { return 1; }; g(); return 3; } };
struct T { ~T() { struct L { int g() { return 2; } }; if (L().g()) return 1; } };
