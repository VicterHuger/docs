import { Config } from 'jest';

import baseConfig from '../jest.config';

const config: Config = {
  ...baseConfig,
  roots: ['<rootDir>'],
  moduleFileExtensions: ['js', 'json', 'ts'],
  rootDir: '.',
  testEnvironment: 'node',
  testRegex: '.e2e-spec.ts$',
  transform: {
    '^.+\\.(t|j)s$': 'ts-jest',
  },
  maxWorkers: 2,
  workerIdleMemoryLimit: '512MB',
  testTimeout: 10000,
  setupFilesAfterEnv: ['./jest-setup-e2e.ts'],
};

export default config;
