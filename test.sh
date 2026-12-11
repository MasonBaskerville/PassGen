
#!/bin/bash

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
encrypted=""
output=""

#argument and variable
while [[ $# -gt 0 ]]; do
    case "$1" in
        --length)
            if [[ -z "$2" ]]; then
                shift
            else
                length="$2"
                shift 2
            fi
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
            path="$2"
            shift 2
            ;;
        --encrypted)
            encrypted="$2"
            shift 2
            ;;
        --output)
            output="$2"
            shift 2
            ;;
        *)
            echo "Uknown argument: $1"
            exit 1
            ;;
    esac
done

#dataset creation
dataset=""
if [[ "$uppercase" == "true" ]]; then
    dataset+="A-Z"
fi
if [[ "$lowercase" == "true" ]]; then
    dataset+="a-z"
fi
if [[ "$symbols" == "true" ]]; then
    dataset+='!$&*@^'
fi
if [[ "$numbers" == "true" ]]; then
    dataset+="0-9"
fi
if [[ -z "$dataset" ]]; then
    echo "needs at least one data type e.g. --lowercase"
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


if [[ "$encrypted" != "" ]]; then
    choice=""
    read -p "encrypt or decrypt? (e/d): " choice
    if [[ "$choice" == "e" ]]; then
        echo "$password" | gpg --symmetric --cipher-algo AES256 --output "${output}.gpg"
        echo "encrypted successfully!"
    elif [[ "$choice" == "d" ]]; then
        gpg --output decrypted.txt --decrypt "$output"
        echo "decrypted successfully!"

    fi
elif [[ -e "$path" ]]; then
    choice=""
    read -p "do you want to append or overwrite this file? (a/o): " choice
    if [[ "$choice" == "a" ]]; then
        echo "$password" >> "$path"
    elif [[ "$choice" == "o" ]]; then
        echo "$password" > "$path"
    else
        echo "$choice was not a valid option"
        exit 1
    fi

elif [[ ! -e "$path" ]]; then
    choice=""
    name=""
    
    read -p "do you want to create this file? (y/n): " choice
    if [[ "$choice" == "y" ]]; then
        echo "$password" > "$path"
        
    else
        exit 0
    fi
else
    echo "invlaid input"
    exit 1
fi


echo "Password: $password"
echo "Length: ${#password}"
echo "Encrypted path: $encrypted_path"



echo "Password length - pre-determined characters: $length"
echo "lowercase enabled $lowercase"
echo "Uppercase enabled: $uppercase"
echo "Symbols : $symbols"
echo "numbers : $numbers"

echo "dataset : $dataset"
