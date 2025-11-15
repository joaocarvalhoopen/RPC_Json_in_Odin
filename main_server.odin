package json_rpc_in_odin

import "core:fmt"

main :: proc( ) {
    fmt.println( "\nStarting RPC Server...\n" )
    run_server( 9999 )
}
