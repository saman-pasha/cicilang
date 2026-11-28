void bad() __attribute__((error("no")));
int main() { bad(); return 0; }
