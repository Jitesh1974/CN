import socket
import threading
import os


def receive(conn):
    while True:
        data = conn.recv(1024).decode()
        if not data or data.lower() == 'exit':
            print("\nClient disconnected.")
            os._exit(0)
        print(f"\nFrom client: {data}")


def start_server():
    server_socket = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
    server_socket.bind(('127.0.0.1', 5000))
    server_socket.listen(1)

    print("Server listening...")
    conn, address = server_socket.accept()
    print(f"Connected to: {address}")

    # receive in the background, send in the main thread
    threading.Thread(target=receive, args=(conn,), daemon=True).start()

    while True:
        message = input()
        conn.send(message.encode())
        if message.lower() == 'exit':
            break

    conn.close()
    server_socket.close()


if __name__ == '__main__':
    start_server()
