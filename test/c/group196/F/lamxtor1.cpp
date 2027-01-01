extern "C" int printf(const char *, ...);
struct S { S() { int made = 1; auto g = [=]() { return made; }; printf("made %d ", g()); } ~S() { auto h = []() { return 1; }; h(); } };
int main() { S s; return 0; }
