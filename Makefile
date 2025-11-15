all_server:
	cp main_server.odin ./server/main_server.odin
	cp rpc_server.odin  ./server/rpc_server.odin
	cp rpc_types.odin   ./server/rpc_types.odin
	odin build ./server -out:./server/server.exe -o:speed

all_client:
	cp main_client.odin ./client/main_client.odin
	cp rpc_client.odin  ./client/rpc_client.odin
	cp rpc_types.odin   ./client/rpc_types.odin
	odin build ./client -out:./client/client.exe -o:speed

clean:
	rm -f  ./server/main_server.odin \
	       ./server/rpc_server.odin \
	       ./server/rpc_types.odin \
	       ./server/server.exe
	rm -f  ./client/main_client.odin \
	       ./client/rpc_client.odin \
	       ./client/rpc_types.odin \
	       ./client/client.exe

run_server:
	./server/server.exe
	
run_client:
	./client/client.exe
