import styled from "styled-components";

const Title = styled.h1`
  font-size: 1.5em;
  text-align: center;
  color: #ffffff;
`;

const StyledForm = styled.form`
  display: flex;
  flex-direction: column;
  align-items: center;
  background: #282c34;
  border: none;
  padding: 0 20px 20px 20px;
  border-radius: 20px;
  height: fit-content;
  width: 400px;
  text-align: left;
`;

const Label = styled.label`
  margin: 10px 0 5px 0;
  color: #cac4c4ff;
  font-weight: bold;
  font-size: 16px;
  align-self: flex-start;
  transition: transform 0.3s ease;
`;

const Input = styled.input`
  padding: 10px;
  margin: 0 0 15px 0px;
  border: none;
  border-radius: 5px;
  width: 95%;

  &:focus {
    outline: none;
    border-color: #031e2fff;
    background-color: #bddef4ff;
  }
`;

const Button = styled.button`
  padding: 10px 20px;
  margin-top: 10px;
  background-color: #042e48ff;
  border: none;
  border-radius: 5px;
  color: #fff;
  font-weight: bolder;
  font-size: 16px;
  cursor: pointer;
  transition: transform 0.3s ease;

  &:hover {
    background-color: #064c77ff;
    transform: scale(1.05);
  }
`;

const ErrorMessage = styled.p`
  color: #ff4d4d;
  font-size: 14px;
  margin: -10px 0 10px 0;
  align-self: flex-start;
`;

export { Title, StyledForm, Label, Input, Button, ErrorMessage };
