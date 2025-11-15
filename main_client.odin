package json_rpc_in_odin

import "core:fmt"
import "core:mem"

main :: proc() {
    
    // Use arena allocator for client
    arena : mem.Arena
    arena_buffer := make( [ ]byte, 10 * 1024 * 1024 ) // 10MB
    defer delete( arena_buffer )
    mem.arena_init( & arena, arena_buffer )
    arena_allocator := mem.arena_allocator( & arena )
    
    fmt.println( "\n--- RPC Client Test Suite ---\n" )
    
    // Test 1: Add
    fmt.println( "Test 1: Add( 5, 3 )" )
    result1, err1 := rpc_add( 5, 3, arena_allocator )
    if err1 != "" {
        
        fmt.printfln( "Error: %s", err1 )
    } else {
        
        fmt.printfln( "Result: %d\n", result1 )
    }
    
    // Test 2: Mul
    fmt.println( "Test 2: Mul( 3.5, 2.0 )" )
    result2, err2 := rpc_mul( 3.5, 2.0, arena_allocator )
    if err2 != "" {
        
        fmt.printfln( "Error: %s", err2 )
    } else {
        
        fmt.printfln( "Result: %f\n", result2 )
    }
    
    // Test 3: Add_Vec
    fmt.println( "Test 3: Add_Vec( [ 1, 2, 3, 4, 5 ], [ 10, 20, 30, 40, 50 ] )")
    vec_a := [ ]int{ 1, 2, 3, 4, 5 }
    vec_b := [ ]int{ 10, 20, 30, 40, 50 }
    result3, err3 := rpc_add_vec( vec_a, vec_b, arena_allocator )
    if err3 != "" {
        
        fmt.printfln( "Error: %s", err3 )
    } else {
        
        fmt.printfln( "Result: %v\n", result3 )
    }
    
    // Test 4: Swap_Vec
    fmt.println( "Test 4: Swap_Vec( [ 1, 2, 3 ], [ 4, 5, 6 ], [ 7, 8, 9 ] )")
    vec1 := [ ]int{ 1, 2, 3 }
    vec2 := [ ]int{ 4, 5, 6 }
    vec3 := [ ]int{ 7, 8, 9 }
    result4a, result4c, err4 := rpc_swap_vec( vec1, vec2, vec3, arena_allocator )
    if err4 != "" {
        
        fmt.printfln( "Error: %s", err4 )
    } else {
        fmt.printfln( "Result a: %v, c: %v\n", result4a, result4c )
    }
    
    // Test 5: Echo_String
    fmt.println( "Test 5: Echo_String( 'Hello, RPC World!' )" )
    result5, err5 := rpc_echo_string( "Hello, RPC World!", arena_allocator )
    if err5 != "" {
        
        fmt.printfln( "Error: %s", err5 )
    } else {
        fmt.printfln( "Result: %s\n", result5 )
    }
    
    // Test 6: Process_Person ( complex struct )
    fmt.println( "Test 6: Process_Person ( complex struct with nested data )" )
    person := Person{
        
        name = "João pés de chumbo",
        age = 30,
        address = Address{
            street = "Rua das Pizzas",
            city = "Lisboa",
            postal_code = "1000-100",
            numbers = [ ]int{ 42, 100, 256 },
        },
        phone_numbers = [ ]string{"+AAA 12345678", "+BBB 123456789"},
    }
    result6, err6 := rpc_process_person( person, arena_allocator )
    if err6 != "" {
        
        fmt.printfln( "Error: %s", err6 )
    } else {
        
        fmt.printfln( "Result: Name=%s, Age=%d, City=%s\n", result6.name, result6.age, result6.address.city )
    }
    
    // Test 7: Transform_Data (deeply nested struct)
    fmt.println( "Test 7: Transform_Data ( deeply nested struct )" )
    data := Data_Container{
        
        id = 42,
        values = [ ]f64{ 1.5, 2.5, 3.5, 4.5 },
        nested = {
            
            flag = true,
            items = [ ]string{ "item1", "item2", "item3" },
        },
        person = Person{
            
            name = "Maria pés de chumbo",
            age = 25,
            address = Address{
                street = "Av. da Alfaces",
                city = "Porto",
                postal_code = "4000-000",
                numbers = [ ]int{ 10, 20, 30 },
            },
            phone_numbers = []string{"+ccc 123456789"},
        },
    }
    result7, err7 := rpc_transform_data( data, arena_allocator )
    if err7 != "" {
        
        fmt.printfln( "Error: %s", err7 )
    } else {
        
        fmt.printfln( "Result: ID=%d, Values=%v, Nested.Flag=%v\n", result7.id, result7.values, result7.nested.flag )
    }
    
    fmt.println( "\n--- All tests completed ---\n")
}
