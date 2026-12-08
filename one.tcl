#sudo apt-get install ns2 -y
# Create a simulator object
set ns [new Simulator]

# Open the nam trace file
set nf [open s1.nam w]
$ns namtrace-all $nf
set nf1 [open s1.tr w]
$ns trace-all $nf1

# Define a 'finish' procedure
proc finish {} {
    global ns nf nf1
    $ns flush-trace
    close $nf
    close $nf1
    exec nam s1.nam &
    exit 0
}

# Create two nodes
set n0 [$ns node]
set n1 [$ns node]

# Create a duplex link between the nodes
$ns duplex-link $n0 $n1 1Mb 10ms DropTail

# Define flow color BEFORE using it
$ns color 1 Blue

# Create a TCP agent and attach it to node n0
set tcp [new Agent/TCP]
$ns attach-agent $n0 $tcp
$tcp set fid_ 1
$tcp set class_ 1

# Create a CBR traffic source and attach it to tcp
set cbr0 [new Application/Traffic/CBR]
$cbr0 set packetSize_ 500
$cbr0 set interval_ 0.005
$cbr0 attach-agent $tcp

# Create a TCP Sink agent and attach it to node n1
set sink0 [new Agent/TCPSink]
$ns attach-agent $n1 $sink0
$sink0 set fid_ 1

# Connect the traffic source with the traffic sink
$ns connect $tcp $sink0

# Schedule events
$ns at 0.5 "$cbr0 start"
$ns at 4.5 "$cbr0 stop"
$ns at 5.0 "finish"

# Run the simulation
$ns run

#for running: ns <file_name>.tcl after running
#sudo dpkg -i nam_1.14_amd64.deb
