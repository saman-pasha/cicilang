/* a floating literal of a suffix under a cast is a constant expression, and no fold (1.6.214; C17 6.6/6) */
static char b1[(int) 3.5L];
static char b2[(int) 3.5];
static char b3[(int) 3.5f];
static char b4[(int) (3.5L)];
static char b5[(int) 3.0e0q];
static char b6[(int) -3.5L + 9];
static char b7[(int) (3.5L + 1)];
int main(void) { return sizeof b1 + sizeof b2 + sizeof b3 + sizeof b4 + sizeof b5 + sizeof b6 + sizeof b7; }
