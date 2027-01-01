struct O { double a; auto operator<=>(const O &) const = default; };
int main() { return 0; }
