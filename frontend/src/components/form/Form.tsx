import { useForm } from "react-hook-form";
import { userApi } from "../../api/userApi";
import type { Error } from "../../api/apiLayer";

import {
  Title,
  StyledForm,
  Label,
  Input,
  Button,
  ErrorMessage,
} from "./Form.style";

type FormData = {
  nome: string;
  sobrenome: string;
  email: string;
  senha: string;
  confirmarSenha: string;
};

const Form: React.FC = () => {
  const {
    register,
    setValue,
    handleSubmit,
    watch,
    trigger,
    formState: { errors },
  } = useForm<FormData>({
    mode: "onChange",
    reValidateMode: "onChange",
  });

  const senha = watch("senha");

  const onSubmit = handleSubmit(async (data) => {
    const nome = data.nome;
    const sobrenome = data.sobrenome;
    const email = data.email;

    try {
      const user = await userApi.getUserByEmail(email);

      if (user) {
        alert("Usuário com esse email já existe!");
        return;
      }
    } catch (err) {
      const error = err as Error;

      if (error.statusCode !== 404) {
        alert(error.message || "Erro ao verificar usuário existente");
        return;
      }
    }

    try {
      await userApi.createUser({
        firtName: data.nome,
        lastName: data.sobrenome,
        email: data.email,
        password: data.senha,
      });

      const message = `\t Nome: ${nome} ${sobrenome}\n\t Email: ${email}`;

      alert(`Usuário registrado com sucesso!\n${message}`);
    } catch (err) {
      const error = err as Error;

      alert(error.message || "Erro ao registrar usuário");
    }
  });

  return (
    <StyledForm onSubmit={onSubmit}>
      <Title>Cadastro de Usuário</Title>
      <Label>Nome</Label>
      <Input
        {...register("nome", {
          required: true,
          pattern: {
            value: /^[A-Za-zÀ-ÿ]+$/,
            message: "Nome inválido",
          },
        })}
        onChange={(e) => {
          let value = e.target.value.toLowerCase();
          value = value.charAt(0).toUpperCase() + value.slice(1);
          setValue("nome", value);
        }}
      />
      {errors.nome && <ErrorMessage>{errors.nome.message}</ErrorMessage>}
      <Label>Sobrenome</Label>
      <Input
        {...register("sobrenome", {
          required: true,
          pattern: {
            value: /^[A-Za-zÀ-ÿ]+$/,
            message: "Sobrenome inválido",
          },
        })}
        onChange={(e) => {
          let value = e.target.value.toLowerCase();
          value = value.charAt(0).toUpperCase() + value.slice(1);
          setValue("sobrenome", value);
        }}
      />
      {errors.sobrenome && (
        <ErrorMessage>{errors.sobrenome.message}</ErrorMessage>
      )}
      <Label>Email</Label>
      <Input
        type="email"
        placeholder="Email"
        {...register("email", {
          required: "Email é obrigatório",
          pattern: {
            value: /^[^\s@]+@[^\s@]+\.[^\s@]+$/,
            message: "Email inválido",
          },
        })}
        onChange={(e) => setValue("email", e.target.value)}
      />
      {errors.email && <ErrorMessage>{errors.email.message}</ErrorMessage>}
      <Label>Senha</Label>
      <Input
        type="password"
        {...register("senha", {
          required: "Senha é obrigatória",
          pattern: {
            value: /^(?=.*[A-Z])(?=.*\d)(?=.*[^A-Za-z0-9]).{6,12}$/,
            message:
              "A senha deve ter entre 6 e 12 caracteres, incluir uma letra maiúscula, um número e um caractere especial.",
          },
        })}
        maxLength={12}
      />
      {errors.senha && <ErrorMessage>{errors.senha.message}</ErrorMessage>}
      <Label>Confirmar Senha</Label>
      <Input
        type="password"
        {...register("confirmarSenha", {
          required: "Confirmação obrigatória",
          validate: (value) =>
            value === senha ||
            "Confirmação de senha inválida (as senhas não coincidem)",
        })}
        onChange={(e) => {
          trigger("confirmarSenha");

          const confirmarSenha = e.target.value;

          if (confirmarSenha === senha) {
            setValue("senha", e.target.value);
          }
        }}
        maxLength={12}
      />
      {errors.confirmarSenha && (
        <ErrorMessage>{errors.confirmarSenha.message}</ErrorMessage>
      )}
      <Button type="submit">Confirmar</Button>
    </StyledForm>
  );
};

export default Form;
