package json_rpc_in_odin

import "core:encoding/json"
import "core:fmt"
import "core:net"
import "core:mem"

call_rpc :: proc ( procedure : RPC_Procedure,
                   params    : $T,
                   result    : ^$R,
                   allocator := context.allocator ) -> 
                 ( err : string ) {
    
    context.allocator = allocator
    
    // Marshal parameters to JSON
    params_bytes, marshal_err := json.marshal( params, allocator = allocator )
    if marshal_err != nil {
        
        return fmt.aprintf( "ERROR : Failed to marshal params: %v", marshal_err )
    }
    defer delete( params_bytes )
    
    // Create request
    request := RPC_Request{
        
        procedure = procedure,
        params = string( params_bytes ),
    }
    
    // Marshal request to bytes
    request_bytes, marshal_err2 := json.marshal( request, allocator = allocator )
    if marshal_err2 != nil {
        
        return fmt.aprintf( "ERROR : Failed to marshal request: %v", marshal_err2 )
    }
    defer delete( request_bytes )
    
    // Connect to server
    endpoint := net.Endpoint{
        
        address = net.IP4_Address{ 127, 0, 0, 1 },
        port = 9999,
    }
    
    socket, dial_err := net.dial_tcp( endpoint )
    if dial_err != nil {
        
        return fmt.aprintf( "ERROR : Failed to connect to server: %v", dial_err )
    }
    defer net.close( socket )
    
    // Send request size
    request_size := len( request_bytes )
    size_buf : [ 4 ]byte
    size_buf[ 0 ] = byte( request_size >> 24 )
    size_buf[ 1 ] = byte( request_size >> 16 )
    size_buf[ 2 ] = byte( request_size >> 8 )
    size_buf[ 3 ] = byte( request_size )
    
    net.send_tcp( socket, size_buf[ : ] )
    
    // Send request data
    total_sent := 0
    for total_sent < request_size {
        
        n, send_err := net.send_tcp( socket, request_bytes[ total_sent : ] )
        if send_err != nil {
            
            return fmt.aprintf( "Failed to send request: %v", send_err )
        }
        total_sent += n
    }
    
    // Read response size
    response_size_buf: [ 4 ]byte
    bytes_read, read_err := net.recv_tcp( socket, response_size_buf[ : ] )
    if read_err != nil || bytes_read != 4 {
        
        return "Failed to read response size"
    }
    
    response_size := ( int( response_size_buf[ 0 ] ) << 24 ) |
                     ( int( response_size_buf[ 1 ] ) << 16 ) |
                     ( int( response_size_buf[ 2 ] ) << 8 ) | 
                       int( response_size_buf[ 3 ] )
    
    // Read response data
    response_buf := make( [ ]byte, response_size, allocator )
    defer delete( response_buf )
    
    total_read := 0
    for total_read < response_size {
        n, recv_err := net.recv_tcp( socket, response_buf[ total_read : ] )
        if recv_err != nil {
            
            return fmt.aprintf( " Failed to read response: %v", recv_err )
        }
        total_read += n
    }
    
    // Unmarshal response
    response: RPC_Response
    unmarshal_err := json.unmarshal( response_buf, & response, allocator = allocator )
    if unmarshal_err != nil {
        
        return fmt.aprintf( "Failed to unmarshal response: %v", unmarshal_err )
    }
    
    if response.error != "" {
        
        return response.error
    }
    
    // Unmarshal result
    result_bytes := transmute( [ ]byte )response.result
    unmarshal_result_err := json.unmarshal( result_bytes, result, allocator = allocator )
    if unmarshal_result_err != nil {
        
        return fmt.aprintf( "Failed to unmarshal result: %v", unmarshal_result_err )
    }
    
    return ""
}

// Helper functions for each RPC call
rpc_add :: proc ( a : int,
                  b : int,
                  allocator := context.allocator ) -> 
                ( result : int,
                  err    : string ) {
                     
    params := Add_Params{ a = a, b = b }
    res    : Add_Result
    err = call_rpc( .Add, params, & res, allocator )
    return res.c, err
}

rpc_mul :: proc ( a : f64,
                  b : f64, 
                  allocator := context.allocator ) -> 
                ( result : f64,
                  err    : string ) {
                     
    params := Mul_Params{ a = a, b = b }
    res    : Mul_Result
    err = call_rpc( .Mul, params, & res, allocator )
    return res.c, err
}

rpc_add_vec :: proc ( a : [ ]int,
                      b : [ ]int,
                      allocator := context.allocator ) -> 
                    ( result : [ ]int,
                      err    : string ) {
                         
    params := Add_Vec_Params{ a = a, b = b }
    res    : Add_Vec_Result
    err = call_rpc( .Add_Vec, params, & res, allocator )
    return res.c, err
}

rpc_swap_vec :: proc ( a : [ ]int,
                       b : [ ]int,
                       c : [ ]int,
                       allocator := context.allocator ) ->
                     ( new_a : [ ]int,
                       new_c : [ ]int,
                       err   : string ) {
                           
    params := Swap_Vec_Params{ a = a, b = b, c = c }
    res    : Swap_Vec_Result
    err = call_rpc( .Swap_Vec, params, & res, allocator )
    return res.a, res.c, err
}

rpc_echo_string :: proc ( my_str : string,
                          allocator := context.allocator ) -> 
                        ( result : string,
                          err    : string ) {
                              
    params := Echo_String_Params{ my_str = my_str }
    res    : Echo_String_Result
    err = call_rpc( .Echo_String, params, & res, allocator )
    return res.res_str, err
}

rpc_process_person :: proc ( person : Person,
                             allocator := context.allocator ) -> 
                           ( result : Person,
                             err    : string ) {
                                 
    params := Process_Person_Params{ person = person }
    res    : Process_Person_Result
    err = call_rpc( .Process_Person, params, & res, allocator )
    return res.person, err
}

rpc_transform_data :: proc ( data : Data_Container,
                             allocator := context.allocator ) -> 
                           ( result : Data_Container,
                             err    : string ) {
                                 
    params := Transform_Data_Params{ data = data }
    res    : Transform_Data_Result
    err = call_rpc( .Transform_Data, params, & res, allocator )
    return res.data, err
}
