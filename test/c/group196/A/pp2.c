static const unsigned char d[] = {
#embed "e.txt"
};
int main(void) { return d[0] - 'h'; }
