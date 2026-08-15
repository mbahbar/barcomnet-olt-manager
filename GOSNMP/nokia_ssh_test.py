import paramiko
import time
import socket

target_ip = "192.168.1.254"
target_port = 22

credentials = [
    ("AdminGPON", "ALC#FGU"),
    ("ONTUSER", "SUGAR2A041"),
    ("support", "theworldinyourhand"),
    ("admin", "admin"),
    ("admin", "1234"),
    ("root", "admin"),
    ("root", "root"),
    ("admin", "admin321"),
    ("userAdmin", "W-dk5pPPrh") # user biasa siapa tau bisa ssh
]

print(f"=========================================")
print(f"SSH LOGIN TEST - {target_ip}")
print(f"=========================================")

# Paramiko client setup
client = paramiko.SSHClient()
client.set_missing_host_key_policy(paramiko.AutoAddPolicy())

for user, password in credentials:
    print(f"\n--- Trying {user} / {password} ---")
    try:
        # Set timeout to 5 seconds
        client.connect(hostname=target_ip, port=target_port, username=user, password=password, timeout=5, auth_timeout=5, banner_timeout=5)
        print(f"  *** LOGIN SUCCESS! ***")
        
        # Try to execute a command
        stdin, stdout, stderr = client.exec_command("show version", timeout=5)
        out = stdout.read().decode().strip()
        if out:
            print(f"  Command output: {out}")
        else:
            # Maybe it's a shell, try invoke_shell
            channel = client.invoke_shell()
            time.sleep(1)
            if channel.recv_ready():
                print(f"  Shell banner: {channel.recv(1024).decode().strip()}")
            channel.send("?\n")
            time.sleep(1)
            if channel.recv_ready():
                print(f"  Available commands: {channel.recv(1024).decode().strip()}")
        
        client.close()
        break
    except paramiko.AuthenticationException:
        print(f"  FAILED: Authentication failed")
    except socket.timeout:
        print(f"  FAILED: Connection timed out")
    except Exception as e:
        print(f"  FAILED: Error - {e}")
    finally:
        client.close()
        time.sleep(1)

print("\n--- SSH Test Complete ---")
