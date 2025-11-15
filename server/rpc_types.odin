package json_rpc_in_odin

import "core:encoding/json"

RPC_Procedure :: enum {
    
    Add,
    Mul,
    Add_Vec,
    Swap_Vec,
    Echo_String,
    Process_Person,
    Transform_Data,
}

RPC_Request :: struct {
    
    procedure : RPC_Procedure,
    params    : string,
}

RPC_Response :: struct {
    
    result : string,
    error  : string,
}

// Example complex structs
Address :: struct {
    
    street      : string,
    city        : string,
    postal_code : string,
    numbers     : [ ]int,
}

Person :: struct {
    
    name          : string,
    age           : int,
    address       : Address,
    phone_numbers : [ ]string,
}

Data_Container :: struct {
    
    id     : int,
    values : [ ]f64,
    nested : struct {
        flag  : bool,
        items : [ ]string,
    },
    person : Person,
}

// Parameter structs for each RPC method
Add_Params :: struct {
    
    a : int,
    b : int,
}

Add_Result :: struct {
    
    c : int,
}

Mul_Params :: struct {
    
    a : f64,
    b : f64,
}

Mul_Result :: struct {
    
    c : f64,
}

Add_Vec_Params :: struct {
    
    a : [ ]int,
    b : [ ]int,
}

Add_Vec_Result :: struct {
    
    c : [ ]int,
}

Swap_Vec_Params :: struct {
    
    a : [ ]int,
    b : [ ]int,
    c : [ ]int,
}

Swap_Vec_Result :: struct {
    
    a : [ ]int,
    c : [ ]int,
}

Echo_String_Params :: struct {
    
    my_str : string,
}

Echo_String_Result :: struct {
    
    res_str : string,
}

Process_Person_Params :: struct {
    
    person : Person,
}

Process_Person_Result :: struct {
    
    person : Person,
}

Transform_Data_Params :: struct {
    
    data : Data_Container,
}

Transform_Data_Result :: struct {
    
    data : Data_Container,
}
