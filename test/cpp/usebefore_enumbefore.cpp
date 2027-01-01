int f() { return Red; }
enum Color { Red = 1 };
int main() { return f() - 1; }
