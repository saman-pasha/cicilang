struct B { friend auto operator<=>(const B &, const B &) = default; int x; };
int main() { return 0; }
