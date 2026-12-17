//TEST:INTERPRET(filecheck=BC): -disasm
//TEST:INTERPRET(filecheck=CHECK):

// Casts that involve a signed integer type must treat the integer as signed in the
// byte-code interpreter. The operands come from function calls so that the casts
// run in the VM instead of being folded at compile time.

float makeFloat(float x)
{
    return x;
}

double makeDouble(double x)
{
    return x;
}

int makeInt(int x)
{
    return x;
}

int64_t makeInt64(int64_t x)
{
    return x;
}

uint makeUInt(uint x)
{
    return x;
}

void main()
{
    float f = makeFloat(-9.0);
    double d = makeDouble(-7.0);
    int i = makeInt(-3);
    int64_t l = makeInt64(-5);
    uint u = makeUInt(3000000000);

    // BC: cast.i32.f32
    // CHECK: float->int: -9
    printf("float->int: %d\n", (int)f);
    // BC: cast.i64.f32
    // CHECK: float->int64: -9
    printf("float->int64: %lld\n", (int64_t)f);
    // BC: cast.i32.f64
    // CHECK: double->int: -7
    printf("double->int: %d\n", (int)d);

    // BC: cast.f32.i32
    // CHECK: int->float: -3.000000
    printf("int->float: %f\n", (float)i);
    // BC: cast.f64.i32
    // CHECK: int->double is negative: 1
    printf("int->double is negative: %d\n", ((double)i < 0.0) ? 1 : 0);
    // BC: cast.f32.i64
    // CHECK: int64->float: -5.000000
    printf("int64->float: %f\n", (float)l);

    // Signed integer widening must sign-extend.
    // BC: cast.i64.i32
    // CHECK: int->int64: -3
    printf("int->int64: %lld\n", (int64_t)i);
    // BC: cast.i32.i16
    // CHECK: int16->int: -3
    printf("int16->int: %d\n", (int)int16_t(i));
    // BC: cast.i32.i8
    // CHECK: int8->int: -3
    printf("int8->int: %d\n", (int)int8_t(i));

    // Unsigned integers keep their unsigned meaning.
    // BC: cast.f32.u32
    // CHECK: uint->float: 3000000000.000000
    printf("uint->float: %f\n", (float)u);
    // BC: cast.i32.u16
    // CHECK: uint16->int: 65533
    printf("uint16->int: %d\n", (int)uint16_t(i));
}
