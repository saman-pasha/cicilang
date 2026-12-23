// an incomplete record's sizes in two functions (1.6.196)
int f(void) { struct U u; return sizeof(struct U); }
int g(void) { struct V *u; return sizeof(*u); }
