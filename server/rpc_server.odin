package json_rpc_in_odin

import "core:encoding/json"
import "core:fmt"
import "core:net"
import "core:os"
import "core:mem"

// RPC Implementation Functions
add :: proc ( a : int,
              b : int ) -> 
            ( c : int ) {
    
    return a + b
}

mul :: proc ( a : f64,
              b : f64 ) -> 
            ( c : f64 ) {
    
    return a * b
}

add_vec :: proc ( a : [ ]int,
                  b : [ ]int,
                  allocator := context.allocator ) -> 
                ( c : [ ]int ) {
                     
    c = make( [ ]int, len( a ), allocator )
    for i in 0 ..< len( a ) {
        
        c[ i ] = a[ i ] + b[ i ]
    }
    return c
}

swap_vec :: proc ( a : [ ]int,
                   b : [ ]int,
                   c : [ ]int,
                   allocator := context.allocator ) -> 
                 ( new_a: [ ]int,
                   new_c: [ ]int ) {
    
    new_a = make( [ ]int, len( b ), allocator )
    new_c = make( [ ]int, len( a ), allocator )
    
    copy( new_a, b )
    copy( new_c, a )
    
    return new_a, new_c
}

echo_string :: proc ( my_str : string ) -> 
                    ( res_str : string ) {
    
    res_str = my_str
    return res_str
}

process_person :: proc( person    : Person,
                        allocator := context.allocator ) -> 
                      ( result : Person ) {
    result = person
    result.name = fmt.aprintf("%s (Processed)", person.name, allocator=allocator)
    result.age = person.age + 1
    return result
}

transform_data :: proc ( data      : Data_Container,
                         allocator := context.allocator ) -> 
                       ( result : Data_Container ) {
    
    result = data
    result.id = data.id * 2
    result.values = make( [ ]f64, len( data.values ), allocator )
    for i in 0 ..< len( data.values ) {
        
        result.values[ i ] = data.values[ i ] * 2.0
    }
    return result
}

handle_rpc_request :: proc ( request_bytes : [ ]byte,
                             allocator     := context.allocator ) -> 
                           ( response_bytes : [ ]byte,
                             err            : json.Marshal_Error ) {

    context.allocator = allocator
    
    // Unmarshal request
    request: RPC_Request
    json_err := json.unmarshal( request_bytes, & request, allocator = allocator )
    if json_err != nil {
        
        response := RPC_Response{
            
            error = fmt.aprintf( "ERROR : Failed to unmarshal request: %v", json_err ),
        }
        response_bytes, err = json.marshal( response, allocator = allocator )
        return
    }
    
    fmt.printfln( "%s()", request.procedure )
    
    response: RPC_Response
    
    switch request.procedure {
    case .Add:
        
        params : Add_Params
        params_bytes := transmute( [ ]byte )request.params
        if json.unmarshal( params_bytes, & params, allocator = allocator ) == nil {
            
            result := Add_Result{ c = add( params.a, params.b ) }
            result_bytes, _ := json.marshal( result, allocator = allocator )
            response.result = string( result_bytes )
        } else {
            
            response.error = "Invalid parameters for Add"
        }
        
    case .Mul:
        
        params : Mul_Params
        params_bytes := transmute( [ ]byte )request.params
        if json.unmarshal( params_bytes, & params, allocator = allocator ) == nil {
            
            result := Mul_Result{ c = mul( params.a, params.b ) }
            result_bytes, _ := json.marshal( result, allocator = allocator )
            response.result = string( result_bytes )
        } else {
            
            response.error = "Invalid parameters for Mul"
        }
        
    case .Add_Vec:
        
        params : Add_Vec_Params
        params_bytes := transmute( [ ]byte )request.params
        if json.unmarshal( params_bytes, & params, allocator = allocator ) == nil {
            
            result := Add_Vec_Result{ c = add_vec( params.a, params.b, allocator ) }
            result_bytes, _ := json.marshal( result, allocator = allocator )
            response.result = string( result_bytes )
        } else {
            
            response.error = "Invalid parameters for Add_Vec"
        }
        
    case .Swap_Vec:
        
        params : Swap_Vec_Params
        params_bytes := transmute( [ ]byte )request.params
        if json.unmarshal( params_bytes, & params, allocator = allocator ) == nil {
            
            new_a, new_c := swap_vec( params.a, params.b, params.c, allocator )
            result := Swap_Vec_Result{ a = new_a, c = new_c }
            result_bytes, _ := json.marshal( result, allocator=allocator )
            response.result = string( result_bytes )
        } else {
            
            response.error = "Invalid parameters for Swap_Vec"
        }
        
    case .Echo_String:
        
        params : Echo_String_Params
        params_bytes := transmute( [ ]byte )request.params
        if json.unmarshal( params_bytes, & params, allocator = allocator ) == nil {
            
            result := Echo_String_Result{ res_str = echo_string( params.my_str ) }
            result_bytes, _ := json.marshal( result, allocator = allocator )
            response.result = string( result_bytes )
        } else {
            
            response.error = "Invalid parameters for Echo_String"
        }
        
    case .Process_Person:
        params : Process_Person_Params
        params_bytes := transmute( [ ]byte )request.params
        if json.unmarshal( params_bytes, & params, allocator = allocator ) == nil {
            
            result := Process_Person_Result{ person = process_person( params.person, allocator ) }
            result_bytes, _ := json.marshal( result, allocator = allocator )
            response.result = string( result_bytes )
        } else {
            
            response.error = "Invalid parameters for Process_Person"
        }
        
    case .Transform_Data:
        
        params : Transform_Data_Params
        params_bytes := transmute( [ ]byte )request.params
        if json.unmarshal( params_bytes, & params, allocator = allocator ) == nil {
            
            result := Transform_Data_Result{ data = transform_data( params.data, allocator ) }
            result_bytes, _ := json.marshal( result, allocator = allocator )
            response.result = string( result_bytes )
        } else {
            
            response.error = "Invalid parameters for Transform_Data"
        }
    }
    
    response_bytes, err = json.marshal( response, allocator = allocator )
    return
}

run_server :: proc ( port: int ) {
    
    endpoint := net.Endpoint{
    
        address = net.IP4_Address{ 127, 0, 0, 1 },
        port = port,
    }
    
    socket, socket_err := net.listen_tcp( endpoint )
    if socket_err != nil {
        
        fmt.eprintfln( "Failed to bind server: %v", socket_err )
        return
    }
    defer net.close(socket)
    
    fmt.printfln( "RPC Server listening on port %d", port )
    
    for {
        
        client, _, accept_err := net.accept_tcp( socket )
        if accept_err != nil {
            
            fmt.eprintfln( "Failed to accept connection: %v", accept_err )
            continue
        }
        
        fmt.println("Client connected")
        
        // Read request size ( 4 bytes )
        size_buf : [ 4 ]byte
        bytes_read, read_err := net.recv_tcp(client, size_buf[:])
        if read_err != nil || bytes_read != 4 {
            
            fmt.eprintfln( "Failed to read request size" )
            net.close( client )
            continue
        }
        
        request_size := ( int( size_buf[ 0 ] ) << 24 ) |
                        ( int( size_buf[ 1 ] ) << 16 ) |
                        ( int( size_buf[ 2 ] ) << 8 ) |
                          int( size_buf[ 3 ] )
        
        // Read request data
        request_buf := make( [ ]byte, request_size )
        defer delete( request_buf )
        
        total_read := 0
        for total_read < request_size {
            
            n, err := net.recv_tcp( client, request_buf[ total_read : ] )
            if err != nil {
                
                fmt.eprintfln( "Failed to read request data: %v", err )
                break
            }
            total_read += n
        }
        
        if total_read != request_size {
            
            net.close(client)
            continue
        }
        
        // Process request
        arena: mem.Arena
        arena_buffer := make( [ ]byte, 10 * 1024 * 1024 ) // 10MB arena
        defer delete( arena_buffer )
        mem.arena_init( & arena, arena_buffer )
        arena_allocator := mem.arena_allocator( & arena )
        
        response_bytes, marshal_err := handle_rpc_request( request_buf, arena_allocator )
        if marshal_err != nil {
            
            fmt.eprintfln( "Failed to marshal response: %v", marshal_err )
            net.close( client )
            continue
        }
        
        // Send response size
        response_size := len( response_bytes )
        response_size_buf: [ 4 ]byte
        response_size_buf[ 0 ] = byte( response_size >> 24 )
        response_size_buf[ 1 ] = byte( response_size >> 16 )
        response_size_buf[ 2 ] = byte( response_size >> 8 )
        response_size_buf[ 3 ] = byte( response_size )
        
        net.send_tcp( client, response_size_buf[ : ] )
        
        // Send response data
        total_sent := 0
        for total_sent < response_size {
            
            n, err := net.send_tcp( client, response_bytes[ total_sent : ] )
            if err != nil {
                
                fmt.eprintfln( "Failed to send response: %v", err )
                break
            }
            total_sent += n
        }
        
        fmt.println( "Response sent\n" )
        net.close( client )
    }
}
