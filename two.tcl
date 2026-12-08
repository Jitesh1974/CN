#sudo apt-get install ns2 -y
# Create a simulator object
set ns [new Simulator]

# Open the Event trace file
set file1 [open out.tr w]
$ns trace-all $file1

# Open the NAM trace file
set file2 [open out.nam w]
$ns namtrace-all $file2

# Define a 'finish' procedure
proc finish {} {
    global ns file1 file2
    $ns flush-trace
    close $file1
    close $file2
    exec nam out.nam &
    exit 0
}

# Create twelve nodes
set n0 [$ns node]
set n1 [$ns node]
set n2 [$ns node]
set n3 [$ns node]
set n4 [$ns node]
set n5 [$ns node]
set n6 [$ns node]
set n7 [$ns node]
set n8 [$ns node]
set n9 [$ns node]
set n10 [$ns node]
set n11 [$ns node]

# Label the nodes
$ns at 1.0 "$n0 label \"FTP\""

# Create links between the nodes
$ns duplex-link $n0 $n1 2Mb 10ms DropTail
$ns duplex-link $n0 $n4 2Mb 10ms DropTail
$ns duplex-link $n1 $n2 2Mb 10ms DropTail
$ns duplex-link $n1 $n5 2Mb 10ms DropTail
$ns duplex-link $n2 $n6 2Mb 10ms DropTail
$ns duplex-link $n2 $n3 2Mb 10ms DropTail
$ns duplex-link $n3 $n7 2Mb 10ms DropTail
$ns duplex-link $n4 $n5 2Mb 10ms DropTail
$ns duplex-link $n4 $n8 2Mb 10ms DropTail
$ns duplex-link $n5 $n6 2Mb 10ms DropTail
$ns duplex-link $n5 $n9 2Mb 10ms DropTail
$ns duplex-link $n6 $n7 2Mb 10ms DropTail
$ns duplex-link $n6 $n10 2Mb 10ms DropTail
$ns duplex-link $n7 $n11 2Mb 10ms DropTail
$ns duplex-link $n8 $n9 2Mb 10ms DropTail
$ns duplex-link $n9 $n10 2Mb 10ms DropTail
$ns duplex-link $n10 $n11 2Mb 10ms DropTail

# Give node orientation (for NAM)
$ns duplex-link-op $n0 $n1 orient right
$ns duplex-link-op $n1 $n2 orient right
$ns duplex-link-op $n2 $n3 orient right
$ns duplex-link-op $n0 $n4 orient down
$ns duplex-link-op $n1 $n5 orient down
$ns duplex-link-op $n2 $n6 orient down
$ns duplex-link-op $n3 $n7 orient down
$ns duplex-link-op $n4 $n5 orient right
$ns duplex-link-op $n5 $n6 orient right
$ns duplex-link-op $n6 $n7 orient right
$ns duplex-link-op $n4 $n8 orient down
$ns duplex-link-op $n5 $n9 orient down
$ns duplex-link-op $n6 $n10 orient down
$ns duplex-link-op $n7 $n11 orient down
$ns duplex-link-op $n8 $n9 orient right
$ns duplex-link-op $n9 $n10 orient right
$ns duplex-link-op $n10 $n11 orient right

# Set Queue Size of link (n4-n5) to 40
$ns queue-limit $n4 $n5 40

# Setup a TCP connection (n0 -> n11)
set tcp [new Agent/TCP]
$ns attach-agent $n0 $tcp
set sink [new Agent/TCPSink]
$ns attach-agent $n11 $sink
$ns connect $tcp $sink
$tcp set fid_ 1
$tcp set window_ 8000
$tcp set packetSize_ 552

# Setup an FTP application over TCP
set ftp [new Application/FTP]
$ftp attach-agent $tcp
$ftp set type_ FTP

# Scheduling the events
$ns at 1.0 "$ftp start"
$ns at 624.0 "$ftp stop"

# Trace Congestion Window and RTT
set file3 [open cwnd_rtt.tr w]
$tcp attach $file3
$tcp trace cwnd_
$tcp trace rtt_

# Call finish procedure
$ns at 625.0 "finish"

# Run the simulation
$ns run

#for running: ns <file_name>.tcl after running
#sudo dpkg -i nam_1.14_amd64.deb
