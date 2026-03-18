import json
import os
from web3 import Web3
from solcx import compile_source, install_solc

install_solc("0.8.0")

ganache_url = "http://127.0.0.1:7545"
w3 = Web3(Web3.HTTPProvider(ganache_url))

w3.eth.default_account = w3.eth.accounts[0]

sol_path = r"C:\Users\nanda\PycharmProjects\mainproject\contract\blood_contract.sol"
deploy_info_path = r"C:\Users\nanda\PycharmProjects\mainproject\contract\blood_deployed.json"

with open(sol_path) as file:
    contract_source = file.read()

compiled_sol = compile_source(contract_source, solc_version="0.8.0")
contract_interface = compiled_sol['<stdin>:BloodBankStorage']

if os.path.exists(deploy_info_path):

    with open(deploy_info_path) as f:
        deploy_data = json.load(f)

    contract = w3.eth.contract(
        address=deploy_data["address"],
        abi=deploy_data["abi"]
    )

else:

    BloodContract = w3.eth.contract(
        abi=contract_interface['abi'],
        bytecode=contract_interface['bin']
    )

    tx_hash = BloodContract.constructor().transact()
    receipt = w3.eth.wait_for_transaction_receipt(tx_hash)

    contract = w3.eth.contract(
        address=receipt.contractAddress,
        abi=contract_interface['abi']
    )

    with open(deploy_info_path, "w") as f:
        json.dump({
            "address": receipt.contractAddress,
            "abi": contract_interface["abi"]
        }, f)


def safe_contract_call(func, *args):
    return getattr(contract.functions, func)(*args).call()


def safe_contract_transact(func, *args):
    tx_hash = getattr(contract.functions, func)(*args).transact()
    return w3.eth.wait_for_transaction_receipt(tx_hash)