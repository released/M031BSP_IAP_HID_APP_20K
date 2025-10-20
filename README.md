# M031BSP_IAP_HID_APP_20K_APP_20K
M031BSP_IAP_HID_APP_20K_APP_20K

update @ 2025/10/20

1. add digit 1 under application code @ APROM 0x3000 address , to erase checksum and return to boot code @ APROM 0x00 address

2. Scenario notice:

	- Boot loader project : IAP_HID 
	
		- APROM_Bootloader.bin : 0x00000 0x2800 (reserve 10K size , to store boot loader code , use flash_calculate.xlsx to calculate)
	
		- when power on , will check power on source (ex : power on reset , nReset)
	
		- use CRC to calculate Application code checksum (address : 0x0000 to 0x7800)
		
		- load Application code checksum , from specific address (at 0x7800)
		
		- if two checksum result are different , will trap in Boot loader , and wait for ISP tool hand-shaking
		
		- if two checksum result are the same , will jump to Application code

		- if reset from application code , will entry timeout counting (10sec) , jump to application code if not receive ISP tool command

![image](https://github.com/released/M031BSP_IAP_HID_APP_20K/blob/main/Under_APROM_z.jpg)
	
	- Application code project : AP
	
		- use SRecord , to calculate application code checksum 
		
		- use SRecord file : srec_cat.exe , check generateChecksum.bat for reference

		- below KEIL compile result , and app code bin/hex compare

![image](https://github.com/released/M031BSP_IAP_HID_APP_20K/blob/main/checksum.jpg)
		
		- at KEIL output file , file name is APROM_application , under \obj folder , 
			
		- check sum calculate will start from 0x2800 to 0x7800 , and store in 0x7800 address with 4 bytes
				
		- after project compile finish , binary size will be 20K (total application code size : 0x5000)
		
		- under terminal , use keyboard , 'z' , 'Z' , will RESET and return to boot loader
		
![image](https://github.com/released/M031BSP_IAP_HID_APP_20K/blob/main/Under_APROM_z.jpg)		
		
		- use ISP tool , to programming Application code project binary (20K) , when under Boot loader flow		
		
		- if plan to use KEIL to programming flash with CRC , refer to below setting
		
![image](https://github.com/released/M031BSP_IAP_HID_APP_20K/blob/main/program_by_KEIL.jpg)
		
			
3. Flash allocation start address

	- APROM_Bootloader.bin : 0x0000 0x2800
	
	- Application code : 0x2800 0x7800
		
	- Chcecksum storage : 0x7800

4. Function assignment

	- debug port : UART0 (PB12/PB13) , in Boot loader an Application code project
	
	- enable CRC , Timer1 module
	
5. Need to use ICP tool , to programm boot loader project file (APROM_Bootloader.bin , Application code )

below is boot loader APROM setting and program APROM , config 

![image](https://github.com/released/M031BSP_IAP_HID_APP_20K/blob/main/APROM_ICP.jpg)

below is boot loader project , Config setting 

![image](https://github.com/released/M031BSP_IAP_HID_APP_20K/blob/main/Config_Bits.jpg)

in Application project , press 'z' , 'Z' will reset to Boot loader 

![image](https://github.com/released/M031BSP_IAP_HID_APP_20K/blob/main/Under_APROM_z.jpg)

in Application project , press '1' will __ERASE__ checksum and reset to Boot loader 

![image](https://github.com/released/M031BSP_IAP_HID_APP_20K/blob/main/Under_APROM_1.jpg)

with ISP tool , set connect and wait USB connection from APROM jump to LDROM , and programming application code

![image](https://github.com/released/M031BSP_IAP_HID_APP_20K/blob/main/ISP_connect.jpg)

when use ISP tool , to update app code FINISH , the boot code message as below
![image](https://github.com/released/M031BSP_IAP_HID_APP_20K/blob/main/LDROM_update_finish.jpg)

below is log message , from boot loader , to application code

![image](https://github.com/released/M031BSP_IAP_HID_APP_20K/blob/main/regular_power_on_check_checksum.jpg)

6. if checksum incorret , trap in boot loader 

![image](https://github.com/released/M031BSP_IAP_HID_APP_20K/blob/main/error_checksum_stay_in_boot_loader.jpg)


