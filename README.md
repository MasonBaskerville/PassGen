# PassGen
this is a password generator which takes in some simple arguments and creates password based upon those arguments and saves them to a file which then gets encrypted by a passphrase set by the user. i aimed to make this password generator as simple to follow whilst keeping it safe.

# Usage

## Arguments
- <b>--length</b> , this sets the desired length of the password. it needs to be a minimum of 8, of course if you dont enter anything it will automatically revert to the default length of 8 characters. if you were to enter something like <b>4</b> for the length then it will throw an error
- <b>--path</b> , this is required for every use case of the app/script , as this points is to the folder. only point to the folder else this will not work. it was designed this way incase you have multiple password files within a folder.
- <b>--uppercase</b> , this includes the uppercase alphabet into possible characters for the password which gets generated.
- <b>--lowercase</b>. this includes the lowercase alphabet into possible characters for the password which gets generated.
- <b>--numbers</b>, this includes numbers 0-9 into the possible characters for the password which gets generated.
- <b>--symbols</b>, this includes certain symbols into the possible characters for the password which gets generated. this is because certain characters take up multiple bytes which can make it a little easier to crack the password, also some characters arent available on all keyboards or password inputs.

## examples
- this shows all data types being used and shows how to format it, P.S the arguments can go in any order. you must use <b>at least one of the data types</b>.
```bash
bash PassGen.sh --length 16 --uppercase --numbers --symbols --path /home/user/documents/passwords/
```
- this shows what to enter if only viewing or changing a passphrase (as shown further down)
```bash
bash PassGen.sh --path /home/user/documents/passwords/
```
## instructions
### base : 
```text
=====================
PassGen
version : 0.0.1
a configurable password generator
=====================
[1] : Create 
[2] : Append 
[3] : View
[4] : Change PassPhrase
Please enter 1,2,3,4 for an option :
```
### example 1 : 
- in the base shown above, you will input either 1,2. you can do 3 and 4 but its more practical to follow example 2 for that. once you enter 1 you will see :
```text
Please enter 1,2,3,4 for an option : 1
Enter a file name (please do not include a file type) : example_file
please enter a password name e.g. email addr : example_name
File created, Password saved and encrypted successfully!
```
- this has created a new encrypted file called example_file holding a password named example_name. the name is just so you can remember what each password is for. you will be prompted to enter a passphrase and re-enter this passphrase, then follow any other prompt which may pop up, this is only a safety check of passphrase length.
- for option 2 you will see : 
```text 
Please enter 1,2,3,4 for an option : 2
Enter a file name (please do not include file type) : example_file
PassPhrase : 
please enter a password name : example_name_append
password appended and encrypted successfully!
```
- this has asked for the passphrase of that file, then asks for a name if that passphrase is correct then appends it to the file and re-encrypts it. you may or may not need to re-enter the passphrase dependant on when you have decided to append a password.

### example 2 :
- in the base shown below, you will input either 3 or 4.once you enter 3 you will see :
```text
Please enter 1,2,3,4 for an option : 3
Enter the file name : example_file
example_name: 6LMHGDI73W1X8P8C
example_name_append: O6PJ35P41LJW45MH
```
- once you have provided the passphrase (again, only if your not viewing immediately) it will output the passwords names and corresponding passwords.
- for option 4 you will see :
```text
Please enter 1,2,3,4 for an option : 4
Enter the file name : example_file
Current passphrase : 
Now choose the new passphrase
Passphrase changed successfully!
```
- here you enter the file you wish to change the passphrase to, then you will input the passphrase (you wont see the password being inputted, as this is a safety standard, dont worry its still being typed in) and it will check if it matched the original/current passphrase. then a prompt will open asking you to enter a new passphrase and re-enter it. you maybe be given some more prompts but they are self explanatory and only if you use a weak passphrase. 

- in this the password wil be 4321, this is so you can test this out yourself.

## installation

### Arch
- please install the source code zip and un zip it where you plan on using this program/script

- install the following dependencies using this command below : 
```text
sudo pacman -S gnupg coreutils bash
```

- next you must either be natively be running a bash terminal or using bash, this method below will work in both instances if there is any confusion : 
```text
bash PassGen.sh *then your arguments and path*
```

### Debian & Ubuntu
- please install the source code zip and un zip it where you plan on using this program/script

- install the following dependencies using the commands below :
```text
sudo apt update
sudo apt install gnupg pinentry-cures
coreutils bash
```
- next you must be running either a bash terminal natively or using bash, this method will work in both instances if there is any confusion : 
```text
bash PassGen.sh *then your arguments and path*
```

### Windows
- this is a little bit more difficult but do able
- firstly you will need to open powershell and run the following command:
```powershell
wsl --install
```
- open the ubuntu app then follow the instructions for the ubuntu instructions above.
- <b>this is untested so it may or may not work!</b>

## extras
- there is a test.sh file which has some debugging within the file in case you believe something is going wrong use that file to test.
- there is a example_file.gpg file, this is an example of the program working, feel free to use the passphrase (4321), to view, add, change passphrase. please do not use this as your actually password folder let alone using the passwords inside it, as everyone else can see these aswell. this is for testing purposes only.
