// (1.6.218) library builtins declared with no prototype and no header
double sqrt();
long labs();
double fmod();
int main(void) { return sqrt(4) + labs(-3) + fmod(5, 3) - 7; }
int k(void) { double floor(); return floor(3); }
