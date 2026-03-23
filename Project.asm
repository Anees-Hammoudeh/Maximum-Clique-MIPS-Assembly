# Anis DarHammouda #1230834 Sec 1
# Ahmad Salameh #1230737 Sec 2
.data
	takeInput: .asciiz "Please Enter file name or path to read the data:" #the massege for user to enter the input file path
	errorFile: .asciiz "Error:the file does not exist or cannot be opened." # error massege if the file has a problem
	invalidMsg: .asciiz "Error: invalid adjacency matrix in the input file." # error massege if the input has a problem
	fullClique: .asciiz "1 2 3 4 5" # for clique 5
	fileName: .asciiz "C:\\Users\\asus\\Desktop\\ArchProject\\input.txt" # my path for testing
	noClique: .asciiz "no cliques has been detected" # massege to print if there is no clique
	inputFile: .space 100 # to take the file path from user
	fileData: .space 200 # make it larger for safety
	graph: .byte 0:25 #space for 25 integer (max of graph is 25 vertix)
	cliqueSize:   .asciiz "Maximum clique size: "     # for printing clique info
	cliqueVerts:  .asciiz "Vertices in maximum clique: "
	newline:   .asciiz "\n"
	outFile:   .asciiz "output.txt"   # output file name
	numBuf:    .space 4  # buffer for digit

.text
.globl main

main:
	# print a statement for user to enter file name
	li $v0, 4
	la $a0, takeInput
	syscall
	
	#read the file name or path
	li $v0,8
	la $a0,inputFile
	li $a1,100
	syscall
		
	 # remove "\n" to read the file correctly
    	la  $t0, inputFile      # t0 pointing to current char
delete_newline:
    	lb  $t1, 0($t0)         # t1 = *t0
    	beq $t1, $zero, done_delete   # if '\0' stop
    	li  $t2, 10             # ASCII for '\n'
    	beq $t1, $t2, make_zero # if it's '\n', replace with '\0'
    	addi $t0, $t0, 1        # move to next char
    	j    delete_newline
make_zero:
    sb  $zero, 0($t0)       # write '\n' rahter than '\0'
done_delete:
	#open file for reading
	li $v0, 13
	la $a0, inputFile
	li $a1,0 # to read only
	li $a2,0  #mode
	syscall
	move $t0, $v0 # file desciptor
	bltz $t0, open_error  # if t0 < 0 open failed and go to print error
	
	#read the file
	li $v0, 14
	move $a0, $t0
	la $a1, fileData
	li $a2, 200
	syscall
	move $s1,$v0 # number of bytes readed
	#convert the data file to a matrix(graph):
    	la   $t0, fileData    # base address of the data readed from file
    	li   $t1, 0     # byte index
   	la   $t2, graph    # base address of graph
   	li   $t3, 0    # count of numbers stored

parse_loop:
    	li   $t4, 25    # stop if we already stored 25 values
    	beq  $t3, $t4, parse_done
    	beq  $t1, $s1, parse_done    # stop if we consumed all read bytes
        # current char = fileData[t1]
    	addu  $t5, $t0, $t1 # &fileData[t1]
    	lb   $t6, 0($t5) # t6 = current char
   	addi $t1, $t1, 1  # t1++

	# skip spaces and newlines
	li   $t7, ' '
	beq  $t6, $t7, parse_loop
	li   $t7, 10 # '\n'
	beq  $t6, $t7, parse_loop
	li   $t7, 13  # '\r'
	beq  $t6, $t7, parse_loop
	li   $t7, 9  # '\t'
	beq  $t6, $t7, parse_loop

	# takes '0' and '1' only
	li   $t7, '0'
	beq  $t6, $t7, store_digit
	li   $t7, '1'
	beq  $t6, $t7, store_digit
    
	j invalidMatrix # if another char neither white space or 1,0 it is invalid input

store_digit:
  	addi $t6, $t6, -48 #Convert ASCII digit '0'–'9' to its numeric value (the difference is 48)
	# store into the graph[][]
	add  $t8, $t2, $t3  # address = base + index
	sb   $t6, 0($t8) # store byte (0 or 1)
	addi $t3, $t3, 1  # count++ (t3 is the number of values)
	j   parse_loop

parse_done:
    	# t3 = number of values stored so we need to check the size of graph we got:
    	li $t4, 4
	beq $t4,$t3, size4
	li $t4, 9
	beq $t4,$t3, size9
	li $t4, 16
	beq $t4,$t3, size16
	li $t4, 25
	beq $t4,$t3, size25
	j invalidMatrix

size4:
	li $s0, 2 # s0 = N which is the real size of the graph
	j endsize
size9:
	li $s0, 3
	j endsize
size16:
	li $s0, 4
	j endsize
size25:
	li $s0, 5
	j endsize
	
endsize:
	#check symmetry and diagonal
	la $s1, graph    # Base address of graph
   	li $t1, 0       # i = 0
FirstLoop:
	beq $t1, $s0, validMatrix  # If i == N so valid and we finish the check
	move $t2, $t1        # j = i
	# Check diagonal since adj[i][i] should be 0
	mul $t0, $t1, $s0    # i * N
	add $t0, $t0, $t2    # + j
	add $t0, $t0, $s1    # + base
	lb $t4, 0($t0)       # Load adj[i][j]
	bgtz $t4, invalidMatrix   # Invalid because adj[i][j] is not 0 

SecondLoop:
	addi $t2, $t2, 1     # j++
	beq $t2, $s0, IncrementI  # If j == N, next i
    
	# Load adj[i][j]
	mul $t0, $t1, $s0
	add $t0, $t0, $t2
	add $t0, $t0, $s1
	lb $t4, 0($t0)
    
	# Load adj[j][i]
	mul $t0, $t2, $s0
	add $t0, $t0, $t1
	add $t0, $t0, $s1
	lb $t5, 0($t0)
    
	# Check symmetry
	bne $t4, $t5, invalidMatrix  # If adj[i][j] != adj[j][i]  invalid
	j SecondLoop # Next j

IncrementI:
	addi $t1, $t1, 1
	j FirstLoop

validMatrix: # see the graph size and go to check its clique
	li $t0, 5
	beq $s0,$t0,go5
	li $t0, 4
	beq $s0,$t0,go4
	li $t0, 3
	beq $s0,$t0,go3
	li $t0, 2
	beq $s0,$t0,go2
##################################### check clique 5
go5:
	li $t8,4
	li $t1,0
FirstLoop5:
	beq $t1, $t8, clique5  # If i == N, valid and we finish the check
	addi $t2, $t1,1        # j = i + 1
    
SecondLoop5:
	beq $t2, $s0, IncrementI5  # If j == N, next i
    
	# Load adj[i][j]
	mul $t0, $t1, $s0
	add $t0, $t0, $t2
	add $t0, $t0, $s1
	lb $t4, 0($t0)
	beq $t4,0,go4
    
	addi $t2, $t2, 1  # j++
	j SecondLoop5  # Next j

IncrementI5:
	addi $t1, $t1, 1
	j FirstLoop5

###############################################check clique 4
go4:
	li $t9,2
	li $t8,4
	li $t0,0              # a = 0
FirstLoop4:
	beq $t0, $t9, go3  # If i == N, valid and we finish the check
	addi $t1, $t0,1    # b = a + 1
SecondLoop4:
	beq $t1, $t8, IncrementA4  # If b == a, next a
	addi $t2,$t1,1  # c = b +1
ThirdLoop4:
	beq $t2,$s0,IncrementB4  # If c == b, next b
	addi $t3,$t2,1  # d = c +1 
FourthLoop4:
	beq $t3,$s0,IncrementC4
	li $t5,1  # flag that is isClique
	# Load adj[a][b]
	mul $t6, $t0, $s0 # a*N
	add $t6, $t6, $t1 # a*N + b
	add $t6, $t6, $s1
	lb $t4, 0($t6)
	beq $t4,$zero,IncrementD4
    
	# Load adj[a][c]
	mul $t6, $t0, $s0 # a*N
	add $t6, $t6, $t2 # a*N + b
	add $t6, $t6, $s1
	lb $t4, 0($t6)
	beq $t4,$zero,IncrementD4
    
	# Load adj[a][d]
	mul $t6, $t0, $s0  # a*N
	add $t6, $t6, $t3  # a*N + b
	add $t6, $t6, $s1
	lb $t4, 0($t6)
	beq $t4,$zero,IncrementD4
    
	# Load adj[b][c]
	mul $t6, $t1, $s0 # a*N
	add $t6, $t6, $t2  # a*N + b
	add $t6, $t6, $s1
	lb $t4, 0($t6)
	beq $t4,$zero,IncrementD4
    
	# Load adj[b][d]
	mul $t6, $t1, $s0 # a*N
	add $t6, $t6, $t3 # a*N + b
	add $t6, $t6, $s1
	lb $t4, 0($t6)
	beq $t4,$zero,IncrementD4
    
	# Load adj[c][d]
	mul $t6, $t2, $s0 # a*N
	add $t6, $t6, $t3 # a*N + b
	add $t6, $t6, $s1
	lb $t4, 0($t6)
	beq $t4,$zero,IncrementD4
    
	j clique4

IncrementA4:
	addi $t0, $t0, 1
	j FirstLoop4

IncrementB4:
	addi $t1, $t1, 1
	j SecondLoop4

IncrementC4:
	addi $t2, $t2, 1
	j ThirdLoop4

IncrementD4:
	addi $t3, $t3, 1
	j FourthLoop4

############################ check clique 3
go3:
	addi $t9,$s0,-2  # max a = N-3
	addi $t8,$s0,-1 # max b = N-2
	li $t0,0  # a = 0
FirstLoop3:
	beq $t0, $t9, go2 # If a == 3, valid and we finish the check
	addi $t1, $t0,1  # b = a + 1
SecondLoop3:
	beq $t1, $t8, IncrementA3  # If b == 3, next a
	addi $t2,$t1,1 # c = b +1
ThirdLoop3:
	beq $t2,$s0,IncrementB3 # If c == N, next b 
	
	# Load adj[a][b]
	mul $t6, $t0, $s0 # a*N
	add $t6, $t6, $t1 # a*N + b
	add $t6, $t6, $s1
	lb $t4, 0($t6)
	beq $t4,$zero,IncrementC3
    
	# Load adj[a][c]
	mul $t6, $t0, $s0 # a*N
	add $t6, $t6, $t2  # a*N + b
	add $t6, $t6, $s1
	lb $t4, 0($t6)
	beq $t4,$zero,IncrementC3
    
	# Load adj[b][c]
	mul $t6, $t1, $s0 # a*N
	add $t6, $t6, $t2 # a*N + b
	add $t6, $t6, $s1
	lb $t4, 0($t6)
	beq $t4,$zero,IncrementC3
    
	j clique3

IncrementA3:
	addi $t0, $t0, 1
	j FirstLoop3

IncrementB3:
	addi $t1, $t1, 1
	j SecondLoop3

IncrementC3:
	addi $t2, $t2, 1
	j ThirdLoop3
    
################################################3
 
go2:
	addi $t8, $s0, -1 ## stop when a == N-1 (a runs 0..N-2)
	li $t1,0  # a = 0
	li $t5, 1
FirstLoop2:
	beq $t1, $t8, clique1  # If a == 4, invalid and we finish the check
	addi $t2, $t1,1 # b = a + 1
    
SecondLoop2:
	beq $t2, $s0, IncrementA2  # If b == N, next a
    
	# Load adj[a][b]
	mul $t0, $t1, $s0
	add $t0, $t0, $t2
	add $t0, $t0, $s1
	lb $t4, 0($t0)
	beq $t4,$t5,clique2
    
	addi $t2, $t2, 1 # b++
	j SecondLoop2 # Next b

IncrementA2:
	addi $t1, $t1, 1
	j FirstLoop2
 

#####################################################33

openOutput:
	# open output file
	li  $v0, 13
	la  $a0, outFile
	li  $a1, 1 # write-only
	li  $a2, 0
	syscall
	move $s7, $v0
	bltz $s7, exit_program #if the file output has failed

	li  $v0, 15
	move $a0, $s7
	la  $a1, cliqueSize
	li  $a2, 21 # (21 chars)
	syscall
    
	addi $t4, $s1, 48 #convert digit to ASCII (difference 48) 
	la   $t5, numBuf
	sb   $t4, 0($t5)

	li   $v0, 15 # write to file
	move $a0, $s7
	la   $a1, numBuf
	li   $a2, 1 
	syscall
    
	# newline
	li  $v0, 15
	move $a0, $s7
	la  $a1, newline
	li  $a2, 1
	syscall

	li  $v0, 15
	move $a0, $s7
	la  $a1, cliqueVerts # "Vertices in maximum clique: "
	li  $a2, 29
	syscall

	jr $ra

closeOutput:
	li  $v0, 16
	move $a0, $s7
	syscall
	j exit_program

clique5:
	li $s1,5
	jal openOutput

	li  $v0, 15
	move $a0, $s7
	la  $a1, fullClique
	li  $a2,9
	syscall

	j closeOutput
    
clique4:
	li $s1,4
	jal openOutput

	# print a ($t0+1)
	addi $t4, $t0, 1
	addi $t4, $t4, 48
	la   $t5, numBuf
	sb   $t4, 0($t5)
	li   $v0, 15
	move $a0, $s7
	la   $a1, numBuf
	li   $a2, 1
	syscall

	# space
	li  $t4, ' '
	sb  $t4, 0($t5)
	li  $v0, 15
	move $a0, $s7
	la  $a1, numBuf
	li  $a2, 1
	syscall

	# print b ($t1+1)
	addi $t4, $t1, 1
	addi $t4, $t4, 48
	sb   $t4, 0($t5)
	li   $v0, 15
	move $a0, $s7
	la   $a1, numBuf
	li   $a2, 1
	syscall

	# space
	li  $t4, ' '
	sb  $t4, 0($t5)
	li  $v0, 15
	move $a0, $s7
	la  $a1, numBuf
	li  $a2, 1
	syscall

	# print c ($t2+1)
	addi $t4, $t2, 1
	addi $t4, $t4, 48
	sb   $t4, 0($t5)
	li   $v0, 15
	move $a0, $s7
	la   $a1, numBuf
	li   $a2, 1
	syscall

	# space
	li  $t4, ' '
	sb  $t4, 0($t5)
	li  $v0, 15
	move $a0, $s7
	la  $a1, numBuf
	li  $a2, 1
	syscall

	# print d ($t3+1)
	addi $t4, $t3, 1
	addi $t4, $t4, 48
	sb   $t4, 0($t5)
	li   $v0, 15
	move $a0, $s7
	la   $a1, numBuf
	li   $a2, 1
	syscall

	j closeOutput


clique3:
	li $s1,3
	jal openOutput
 
	# print a ($t0+1)
	addi $t4, $t0, 1
	addi $t4, $t4, 48
	la   $t5, numBuf
	sb   $t4, 0($t5)
	li   $v0, 15
	move $a0, $s7
	la   $a1, numBuf
	li   $a2, 1
	syscall

	# space
	li  $t4, ' '
	sb  $t4, 0($t5)
	li  $v0, 15
	move $a0, $s7
	la  $a1, numBuf
	li  $a2, 1
	syscall

	# print b ($t1+1)
	addi $t4, $t1, 1
	addi $t4, $t4, 48
	sb   $t4, 0($t5)
	li   $v0, 15
	move $a0, $s7
	la   $a1, numBuf
	li   $a2, 1
	syscall

	# space
	li  $t4, ' '
	sb  $t4, 0($t5)
	li  $v0, 15
	move $a0, $s7
	la  $a1, numBuf
	li  $a2, 1
	syscall

	# print c ($t2+1)
	addi $t4, $t2, 1
	addi $t4, $t4, 48
	sb   $t4, 0($t5)
	li   $v0, 15
	move $a0, $s7
	la   $a1, numBuf
	li   $a2, 1
	syscall

	j closeOutput

clique2:
	li $s1,2
	jal openOutput

	# print a ($t1+1)
	addi $t4, $t1, 1
	addi $t4, $t4, 48
	la   $t5, numBuf
	sb   $t4, 0($t5)
	li   $v0, 15
	move $a0, $s7
	la   $a1, numBuf
	li   $a2, 1
	syscall

	# space
	li  $t4, ' '
	sb  $t4, 0($t5)
	li  $v0, 15
	move $a0, $s7
	la  $a1, numBuf
	li  $a2, 1
	syscall

	# print b ($t2+1)
	addi $t4, $t2, 1
	addi $t4, $t4, 48
	sb   $t4, 0($t5)
	li   $v0, 15
	move $a0, $s7
	la   $a1, numBuf
	li   $a2, 1
	syscall

	j closeOutput

clique1:
	# open output file
	li  $v0, 13
	la  $a0,outFile
	li  $a1, 1
	li  $a2, 0
	syscall
	move $s7, $v0
	bltz $s7, exit_program

	# write no clique msg
	li  $v0, 15
	move $a0, $s7
	la  $a1, noClique
	li  $a2, 28
	syscall

	j closeOutput
    
invalidMatrix:
	# open output file
	li  $v0, 13
	la  $a0, outFile
	li  $a1, 1
	li  $a2, 0
	syscall
	move $s7, $v0
	bltz $s7, exit_program

	# write that there is no clique
	li  $v0, 15
	move $a0, $s7
	la  $a1, invalidMsg
	li  $a2, 51
	syscall

	j closeOutput

open_error:
	# open output file
	li  $v0, 13
	la  $a0, outFile
	li  $a1, 1 # write only
	li  $a2, 0
	syscall
	move $s7, $v0 
	bltz $s7, exit_program

	# write errorFile string
	li  $v0, 15
	move $a0, $s7
	la  $a1, errorFile
	li  $a2, 50
	syscall

	# close file
	li  $v0, 16
	move $a0, $s7
	syscall

exit_program:
	li  $v0, 10
	syscall
