Para implementar o sistema de garantia nas emissões de gift cards, vamos criar um contrato inteligente que gerencie o lastro e permita consultas transparentes.

Contrato de Garantia

// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/security/ReentrancyGuard.sol";

contract GarantiaGiftCard {
    // Estrutura para armazenar lastro por comerciante
    struct Lastro {
        uint256 saldo;
        uint256 totalTransacoes;
        mapping(uint256 => Transacao) transacoes;
    }

    // Estrutura para armazenar informações de transações
    struct Transacao {
        uint256 valor;
        uint256 timestamp;
        bool resgatada;
    }

    // Mapeamento de lastros por endereço do comerciante
    mapping(address => Lastro) public lastros;

    // Eventos para rastreamento
    event LastroDeposito(address comerciante, uint256 valor);
    event LastroResgate(address comerciante, uint256 valor);
    event TransacaoRegistrada(address comerciante, uint256 id, uint256 valor);

    // Modificadores para validação
    modifier apenasComLastro() {
        require(lastros[msg.sender].saldo > 0, "Lastro insuficiente");
        _;
    }

    // Funções de gerenciamento do lastro
    function depositarLastro(uint256 _valor) external {
        require(_valor > 0, "Valor deve ser positivo");
        
        Lastro storage lastro = lastros[msg.sender];
        lastro.saldo += _valor;
        
        emit LastroDeposito(msg.sender, _valor);
    }

    function resgatarLastro(uint256 _valor) external apenasComLastro {
        Lastro storage lastro = lastros[msg.sender];
        require(_valor <= lastro.saldo, "Valor superior ao saldo disponível");
        
        lastro.saldo -= _valor;
        emit LastroResgate(msg.sender, _valor);
    }

    // Funções de registro e consulta de transações
    function registrarTransacao(uint256 _valor) external apenasComLastro {
        Lastro storage lastro = lastros[msg.sender];
        uint256 transacaoId = lastro.totalTransacoes++;
        
        lastro.transacoes[transacaoId] = Transacao({
            valor: _valor,
            timestamp: block.timestamp,
            resgatada: false
        });
        
        emit TransacaoRegistrada(msg.sender, transacaoId, _valor);
    }

    // Funções de consulta
    function consultarSaldo(address _comerciante) external view returns (uint256) {
        return lastros[_comerciante].saldo;
    }

    function consultarTransacoes(address _comerciante) 
        external 
        view 
        returns (uint256[] memory) 
    {
        Lastro storage lastro = lastros[_comerciante];
        uint256[] memory transacoesIds = new uint256[](lastro.totalTransacoes);
        
        for(uint256 i = 0; i < lastro.totalTransacoes; i++) {
            transacoesIds[i] = i;
        }
        
        return transacoesIds;
    }

    function consultarTransacao(address _comerciante, uint256 _transacaoId) 
        external 
        view 
        returns (uint256, uint256, bool) 
    {
        Lastro storage lastro = lastros[_comerciante];
        Transacao storage transacao = lastro.transacoes[_transacaoId];
        
        return (transacao.valor, transacao.timestamp, transacao.resgatada);
    }
}
Interface de Consulta

// services/garantia.ts
import { ethers } from 'ethers'

export class GarantiaService {
  private contrato: ethers.Contract

  constructor(contratoAddress: string, provider: ethers.providers.Provider) {
    this.contrato = new ethers.Contract(contratoAddress, GarantiaAbi, provider)
  }

  async consultarSaldo(comerciante: string): Promise<string> {
    return await this.contrato.consultarSaldo(comerciante)
  }

  async listarTransacoes(comerciante: string): Promise<Array<{
    id: string
    valor: string
    timestamp: string
    resgatada: boolean
  }>> {
    const transacoesIds = await this.contrato.consultarTransacoes(comerciante)
    const transacoes = []

    for (const id of transacoesIds) {
      const transacao = await this.contrato.consultarTransacao(comerciante, id)
      transacoes.push({
        id: id.toString(),
        valor: ethers.utils.formatEther(transacao[0]),
        timestamp: new Date(transacao[1] * 1000).toLocaleString('pt-BR'),
        resgatada: transacao[2]
      })
    }

    return transacoes
  }
}
Componente de Consulta React

// components/GarantiaConsulta.tsx
import { useState, useEffect } from 'react'
import { Card, CardContent, CardHeader, CardTitle } from '@/components/ui/card'
import { Table, TableBody, TableCell, TableHead, TableHeader, TableRow } from '@/components/ui/table'
import { Input } from '@/components/ui/input'
import { Alert, AlertDescription } from '@/components/ui/alert'
import { Search } from 'lucide-react'

export const GarantiaConsulta = () => {
  const [comerciante, setComerciante] = useState('')
  const [saldo, setSaldo] = useState('0')
  const [transacoes, setTransacoes] = useState([])
  const [mensagem, setMensagem] = useState('')

  const consultarGarantia = async () => {
    try {
      const service = new GarantiaService(
        process.env.NEXT_PUBLIC_GARANTIA_CONTRATO!,
        new ethers.providers.JsonRpcProvider()
      )

      const saldoEth = await service.consultarSaldo(comerciante)
      const transacoesList = await service.listarTransacoes(comerciante)

      setSaldo(ethers.utils.formatEther(saldoEth))
      setTransacoes(transacoesList)
      setMensagem('Consulta realizada com sucesso!')
    } catch (erro) {
      setMensagem(`Erro na consulta: ${erro.message}`)
    }
  }

  return (
    <div className="max-w-4xl mx-auto p-6 space-y-6">
      <Card>
        <CardHeader>
          <CardTitle>Consulta de Garantia</CardTitle>
        </CardHeader>
        <CardContent className="space-y-4">
          <div className="flex gap-4">
            <Input
              placeholder="Endereço do comerciante"
              value={comerciante}
              onChange={(e) => setComerciante(e.target.value)}
              className="flex-1"
            />
            <Button onClick={consultarGarantia}>
              <Search className="mr-2 h-4 w-4" />
              Consultar
            </Button>
          </div>

          {mensagem && (
            <Alert variant={mensagem.includes('sucesso') ? 'default' : 'destructive'}>
              <AlertDescription>{mensagem}</AlertDescription>
            </Alert>
          )}

          {saldo !== '0' && (
            <div className="space-y-4">
              <div className="text-lg font-medium">
                Saldo em Lastro: {saldo} ETH
              </div>

              <Table>
                <TableHeader>
                  <TableRow>
                    <TableHead>ID</TableHead>
                    <TableHead>Valor</TableHead>
                    <TableHead>Data</TableHead>
                    <TableHead>Status</TableHead>
                  </TableRow>
                </TableHeader>
                <TableBody>
                  {transacoes.map((transacao) => (
                    <TableRow key={transacao.id}>
                      <TableCell>{transacao.id}</TableCell>
                      <TableCell>{transacao.valor} ETH</TableCell>
                      <TableCell>{transacao.timestamp}</TableCell>
                      <TableCell>
                        {transacao.resgatada ? 'Resgatada' : 'Disponível'}
                      </TableCell>
                    </TableRow>
                  ))}
                </TableBody>
              </Table>
            </div>
          )}
        </CardContent>
      </Card>
    </div>
  )
}
