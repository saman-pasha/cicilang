struct X { X() = delete; X(int) = delete; X(char *); };
struct Y { Y(int) = delete; Y(char *); Y(const Y &) = delete; };
int main() { X x; X b[2]; const X c; Y y(3); Y z((char *) 0); X w(4); return 0; }
