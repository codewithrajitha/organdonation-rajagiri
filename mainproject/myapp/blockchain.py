import json
import os
from web3 import Web3
from solcx import compile_source, install_solc
import logging

# --------------------------------------------------
# LOGGING
# --------------------------------------------------
logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

# --------------------------------------------------
# INSTALL SOLC (match your Solidity pragma)
# --------------------------------------------------
install_solc("0.8.0")

# --------------------------------------------------
# CONNECT TO GANACHE
# --------------------------------------------------
GANACHE_URL = "http://127.0.0.1:7545"
w3 = Web3(Web3.HTTPProvider(GANACHE_URL))

if not w3.is_connected():
    raise Exception("❌ Failed to connect to Ganache")

w3.eth.default_account = w3.eth.accounts[0]

print("✅ Connected to Ganache")
print("Default Account:", w3.eth.default_account)

# --------------------------------------------------
# PATH CONFIG
# --------------------------------------------------
BASE_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

sol_path = os.path.join(BASE_DIR, "contract", "donations.sol")
deploy_info_path = os.path.join(BASE_DIR, "contract", "donations_deployed.json")

# --------------------------------------------------
# LOAD & COMPILE CONTRACT
# --------------------------------------------------
with open(sol_path, "r") as file:
    contract_source = file.read()

compiled_sol = compile_source(contract_source, solc_version="0.8.0")

# ⚠️ Must match your contract name EXACTLY
contract_interface = compiled_sol['<stdin>:HospitalManagement']

print("✔ Contract Compiled Successfully")

# --------------------------------------------------
# LOAD OR DEPLOY CONTRACT
# --------------------------------------------------
if os.path.exists(deploy_info_path):

    with open(deploy_info_path, "r") as f:
        deploy_data = json.load(f)

    contract_address = deploy_data["address"]
    abi = deploy_data["abi"]

    contract = w3.eth.contract(
        address=Web3.to_checksum_address(contract_address),
        abi=abi
    )

    print("✔ Contract Loaded:", contract_address)

else:

    print("🚀 Deploying New Contract...")

    HospitalContract = w3.eth.contract(
        abi=contract_interface['abi'],
        bytecode=contract_interface['bin']
    )

    tx_hash = HospitalContract.constructor().transact()
    tx_receipt = w3.eth.wait_for_transaction_receipt(tx_hash)

    contract_address = tx_receipt.contractAddress
    abi = contract_interface["abi"]

    with open(deploy_info_path, "w") as f:
        json.dump({
            "address": contract_address,
            "abi": abi
        }, f, indent=4)

    contract = w3.eth.contract(
        address=Web3.to_checksum_address(contract_address),
        abi=abi
    )

    print("✅ Contract Deployed:", contract_address)

# --------------------------------------------------
# SAFE READ
# --------------------------------------------------
def safe_contract_call(function_name, *args):
    try:
        func = getattr(contract.functions, function_name)
        return func(*args).call()

    except Exception as e:
        logger.error(f"Call failed → {function_name}: {e}")
        return None


# --------------------------------------------------
# SAFE WRITE (Used for BOTH organ & blood)
# --------------------------------------------------
def safe_contract_transact(function_name, *args):
    try:
        func = getattr(contract.functions, function_name)

        tx_hash = func(*args).transact({
            "from": w3.eth.default_account,
            "gas": 3000000
        })

        receipt = w3.eth.wait_for_transaction_receipt(tx_hash)

        if receipt.status != 1:
            raise Exception("Transaction failed")

        print("⛓ Transaction Hash:", receipt.transactionHash.hex())

        return receipt

    except Exception as e:
        logger.error(f"Transaction failed → {function_name}: {e}")
        raise