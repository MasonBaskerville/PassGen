
#!/bin/bash
umask 077
breaker="====================="
application="PassGen"
version=0.0.1
description="a configurable password generator"

echo "$breaker"
echo "$application"
echo "version : $version"
echo "$description"
echo "$breaker"

#variable init
length=16
uppercase="false"
lowercase="false"
symbols="false"
numbers="false"
path=""


#argument and variable
while [[ $# -gt 0 ]]; do
    case "$1" in
        --length)
            if [[ ! "$2" =~ ^[0-9]+$ ]] || (( 10#$2 < 8 )); then
                echo "--length needs a whole number of 8 or more" >&2
                exit 1
            fi
            length=$((10#$2))
            shift 2
            
            ;;
        --uppercase)
            uppercase=true
            shift
            ;;
        --lowercase)
            lowercase=true
            shift
            ;;
        --symbols)
            symbols=true
            shift
            ;;
        --numbers)
            numbers=true
            shift
            ;;
        --path)
            if [[ -z "$2" || "$2" == --* ]]; then
                echo "--path needs a folder"
                exit 1
            fi
            path="$2"
            shift 2
            ;;
        *)
            echo "Unknown argument: $1" >&2
            exit 1
            ;;
    esac
done

#dataset creation
generate_password(){
    dataset=""
    count=0
    if [[ "$uppercase" == "true" ]]; then
        dataset+="A-Z"
        ((count++))
    fi
    if [[ "$lowercase" == "true" ]]; then
        dataset+="a-z"
        ((count++))
    fi
    if [[ "$symbols" == "true" ]]; then
        dataset+='!$&*@^'
        ((count++))
    fi
    if [[ "$numbers" == "true" ]]; then
    dataset+="0-9"
    ((count++))
    fi
    if [[ ! "$uppercase" && ! "$lowercase" && ! "$symbols" && ! "$numbers" ]]; then
        echo "there should be at least one data type!"
        exit 1
    fi
    if (( length < count )); then
        echo "--length must be at least $count to fit one of each type" >&2
        exit 1
    fi
    password=""

    if [[ "$uppercase" == "true" ]]; then
        character=$(tr -dc 'A-Z' < /dev/urandom | head -c 1)
        password+="$character"
    fi
    if [[ "$lowercase" == "true" ]]; then
        character=$(tr -dc 'a-z' < /dev/urandom | head -c 1)
        password+="$character"
    fi
    if [[ "$numbers" == "true" ]]; then
        character=$(tr -dc '0-9' < /dev/urandom | head -c 1)
        password+="$character"
    fi
    if [[ "$symbols" == "true" ]]; then
        character=$(tr -dc '!$&*@^' < /dev/urandom | head -c 1)
        password+="$character"
    fi
    (( length -= ${#password}))

    password+=$(tr -dc "$dataset" < /dev/urandom | head -c "$length")
    password=$(printf "%s" "$password" | fold -w1 | shuf --random-source=/dev/urandom | tr -d '\n')


    if [[ "$uppercase" == "true" && ! "$password" =~ [A-Z] ]]; then
        echo "doesnt contain uppercase characters"
    fi
    if [[ "$lowercase" == "true" && ! "$password" =~ [a-z] ]]; then
        echo "doesnt contain lowercase characters"
    fi
    if [[ "$numbers" == "true" && ! "$password" =~ [0-9] ]]; then
        echo "doesnt contain integer characters"
    fi
    if [[ "$symbols" == "true" && ! "$password" =~ [\!\$\&\*\@\^] ]]; then
        echo "doesnt contain symbolic characters"
    fi
}


#menu
menu(){
    echo "[1] : Create "
    echo "[2] : Append "
    echo "[3] : View"
    echo "[4] : Change PassPhrase"
}
passphrase(){
    gpg --batch --quiet --pinentry-mode loopback --passphrase-fd 3 --decrypt "$1" 3< <(printf '%s' "$2") > /dev/null 2>&1
}

#passgen option functioning
choice=""
menu
read -r -p "Please enter 1,2,3,4 for an option : " choice

#create
if [[ "$choice" == "1" ]]; then
    gpgconf --reload gpg-agent
    generate_password

    if [[ ! -d "$path" ]]; then
        echo "no directory was given"
        exit 1
    else
        file=""
        valid="false"
        read -r -p "Enter a file name (please do not include a file type) : " file
        while [[ "$valid" == "false" ]]; do
            if [[ -n "$file" && "$file" != */* ]]; then
                valid="true"
            else
                echo "invalid file name!"
                read -r -p "Enter a file name (please do not include a file type) : " file
            fi
        done
        gpgfile="$path/${file}.gpg"
        if [[ -f "$gpgfile" ]]; then
            echo "File already exists"
            exit 1
        else
            passname=""
            read -r -p "please enter a password name e.g. email addr : " passname
            while [[ -z "$passname" ]]; do
                echo "the password name cannot be empty!"
                read -r -p "please enter a password name e.g. email addr : " passname
            done
            printf "%-8s: %s\n" "$passname" "$password" | gpg --symmetric --cipher-algo AES256 --output "$gpgfile"
            
            echo "File created, Password saved and encrypted successfully!"
        fi
    fi

#append
elif [[ "$choice" == "2" ]]; then
    gpgconf --reload gpg-agent
    generate_password
    if [[ ! -d "$path" ]]; then
        echo "no directory was given"
        exit 1
    else
        file=""
        valid="false"
        read -r -p "Enter a file name (please do not include file type) : " file
        while [[ "$valid" == "false" ]]; do
            if [[ -n "$file" && "$file" != */* ]]; then
                valid="true"
            else
                echo "invalid file name!"
                read -r -p "Enter a file name (please do not include a file type) : " file
            fi
        done
        
        encrypted="$path/${file}.gpg"
        if [[ ! -f "$encrypted" ]]; then
            echo "File does not exist"
            exit 1
        fi
        read -r -s -p "PassPhrase : " vault_pass
        echo

        if ! existing=$(gpg --batch --quiet --pinentry-mode loopback --passphrase-fd 3 --decrypt "$encrypted" 3< <(printf '%s' "$vault_pass") 2>/dev/null); then
            echo "wrong passphrase, nothing was changed"
            exit 1
        fi
        passname=""
        read -r -p "please enter a password name : " passname
        while [[ -z "$passname" ]]; do
            echo "the password name cannot be empty!"
            read -r -p "please enter a password name : " passname
        done

        trap 'rm -f "$encrypted.new"' EXIT
        if ! { printf '%s\n' "$existing"; printf "%-8s: %s\n" "$passname" "$password";} | gpg --batch --quiet --pinentry-mode loopback --passphrase-fd 3 --symmetric --cipher-algo AES256 --output "$encrypted.new" 3< <(printf '%s' "$vault_pass"); then
            echo "could not encrypt, nothing was changed"
            exit 1
        fi

        mv "$encrypted.new" "$encrypted"
        unset vault_pass existing
        echo "password appended and encrypted successfully!"
    fi
#view
elif [[ "$choice" == "3" ]]; then
    gpgconf --reload gpg-agent
    if [[ ! -d "$path" ]]; then
        echo "directory does not exist!"
        exit 1
    else
        file=""   
        read -r -p "Enter the file name : " file
        encrypted="$path/${file}.gpg"
        if [[ -f "$encrypted" ]]; then
            
            if ! gpg --quiet --decrypt "$encrypted"; then
                echo "could not decrypt the file"
                exit 1
            fi
            exit 0
            
        else
            echo "file not found!"
            exit 1
        fi
    fi
#passphrase changing
elif [[ "$choice" == "4" ]]; then
    if [[ ! -d "$path" ]]; then
        echo "directory does not exist!"
        exit 1
    fi
    read -r -p "Enter the file name : " file
    encrypted="$path/${file}.gpg"
    if [[ ! -f "$encrypted" ]]; then
        echo "file not found!"
        exit 1
    fi
    read -r -s -p "Current passphrase : " old_pass
    echo
    if ! existing=$(gpg --batch --quiet --pinentry-mode loopback --passphrase-fd 3 --decrypt "$encrypted" 3< <(printf '%s' "$old_pass") 2>/dev/null); then
        echo "wrong passphrase, nothing was changed"
        exit 1
    fi
    trap 'rm -f "$encrypted.new"' EXIT
    echo "Now choose the new passphrase"
    if ! printf '%s\n' "$existing" | gpg --symmetric --cipher-algo AES256 --output "$encrypted.new"; then
        echo "could not encrypt, nothing was changed"
        exit 1
    fi
    mv "$encrypted.new" "$encrypted"
    unset old_pass existing
    echo "Passphrase changed successfully!"
#error handle
else
    echo "invalid option!"
    exit 1    
fi




echo "Password: $password"
echo "Length: ${#password}"




echo "Password length - pre-determined characters: $length"
echo "lowercase enabled $lowercase"
echo "Uppercase enabled: $uppercase"
echo "Symbols : $symbols"
echo "numbers : $numbers"

echo "dataset : $dataset"
