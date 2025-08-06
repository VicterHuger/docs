-- CreateEnum
CREATE TYPE "CameraType" AS ENUM ('TWO_DIMENSIONAL', 'THREE_DIMENSIONAL');

-- CreateEnum
CREATE TYPE "UserRole" AS ENUM ('ADMIN', 'SUPERVISOR', 'USER');

-- CreateEnum
CREATE TYPE "UserLanguage" AS ENUM ('PT_BR', 'EN', 'ES');

-- CreateEnum
CREATE TYPE "UserProfile" AS ENUM ('SECURITY_TECHNICIAN', 'IT', 'ELECTRICIAN');

-- CreateEnum
CREATE TYPE "MediaType" AS ENUM ('IMAGE', 'VIDEO');

-- CreateEnum
CREATE TYPE "SourceType" AS ENUM ('CLOUD_CAMERA', 'EDGE_CAMERA');

-- CreateEnum
CREATE TYPE "ActuatorType" AS ENUM ('SMART_WATCH', 'LED_VEST');

-- CreateEnum
CREATE TYPE "InfractionSeverity" AS ENUM ('LOW', 'MEDIUM', 'HIGH', 'STOPPAGE');

-- CreateTable
CREATE TABLE "Account" (
    "id" TEXT NOT NULL,
    "userId" TEXT NOT NULL,
    "type" TEXT NOT NULL,
    "provider" TEXT NOT NULL,
    "providerAccountId" TEXT NOT NULL,
    "refresh_token" TEXT,
    "access_token" TEXT,
    "expires_at" INTEGER,
    "token_type" TEXT,
    "scope" TEXT,
    "id_token" TEXT,
    "session_state" TEXT,
    "ext_expires_in" INTEGER,

    CONSTRAINT "Account_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "User" (
    "id" TEXT NOT NULL,
    "name" TEXT,
    "email" TEXT,
    "occupation" TEXT,
    "phone" TEXT,
    "emailVerified" TIMESTAMP(3),
    "image" TEXT,
    "registration" TEXT,
    "controlNumber" TEXT,
    "shouldCompleteProfile" BOOLEAN NOT NULL DEFAULT true,
    "role" "UserRole" NOT NULL DEFAULT 'USER',
    "language" "UserLanguage" NOT NULL DEFAULT 'PT_BR',
    "profile" "UserProfile",
    "teamId" TEXT,
    "deviceId" TEXT,

    CONSTRAINT "User_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "devices" (
    "id" TEXT NOT NULL,
    "key" TEXT NOT NULL,
    "deviceModel" TEXT,
    "operatingSystem" TEXT,
    "operatingSystemVersion" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "devices_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "ApiKey" (
    "id" TEXT NOT NULL,
    "key" TEXT NOT NULL,
    "userId" TEXT,
    "enabled" BOOLEAN NOT NULL DEFAULT true,
    "lastUsedAt" TIMESTAMP(3),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "ApiKey_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "VerificationToken" (
    "identifier" TEXT NOT NULL,
    "token" TEXT NOT NULL,
    "expires" TIMESTAMP(3) NOT NULL
);

-- CreateTable
CREATE TABLE "MediaProjection" (
    "id" TEXT NOT NULL,
    "smacId" TEXT,
    "url" TEXT,
    "location" TEXT,
    "score" INTEGER,
    "type" "MediaType" NOT NULL DEFAULT 'IMAGE',
    "source" JSONB,
    "deviations" JSONB[],
    "serviceId" TEXT NOT NULL,
    "timestamp" TIMESTAMP(3),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,
    "videoId" TEXT,
    "imageCapturedTime" DOUBLE PRECISION,
    "isManualDeviation" BOOLEAN DEFAULT false,

    CONSTRAINT "MediaProjection_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Source" (
    "id" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "type" "SourceType" NOT NULL DEFAULT 'CLOUD_CAMERA',
    "metadata" JSONB,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "Source_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Team" (
    "id" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "licensePlate" TEXT,
    "sourceId" TEXT,
    "processId" TEXT,
    "companyId" TEXT,
    "localityId" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "Team_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "ProfessionalsOnTeams" (
    "teamId" TEXT NOT NULL,
    "professionalId" TEXT NOT NULL,
    "assignedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "assignedBy" TEXT NOT NULL,

    CONSTRAINT "ProfessionalsOnTeams_pkey" PRIMARY KEY ("teamId","professionalId")
);

-- CreateTable
CREATE TABLE "Professional" (
    "id" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "company" TEXT NOT NULL,
    "userId" TEXT,

    CONSTRAINT "Professional_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "ServiceProjection" (
    "id" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "activityType" JSONB NOT NULL,
    "city" TEXT,
    "location" TEXT,
    "startedAt" TIMESTAMP(3),
    "finishedAt" TIMESTAMP(3),
    "teams" JSONB[],
    "score" INTEGER,
    "sources" JSONB[],
    "deviations" JSONB[],
    "status" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "ServiceProjection_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "ServiceEvent" (
    "id" TEXT NOT NULL,
    "streamId" TEXT NOT NULL,
    "type" TEXT NOT NULL,
    "payload" JSONB NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "version" INTEGER NOT NULL,
    "actor" TEXT,

    CONSTRAINT "ServiceEvent_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "RuleTemplate" (
    "id" TEXT NOT NULL,
    "activityTypeId" TEXT NOT NULL,

    CONSTRAINT "RuleTemplate_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "RuleQuestion" (
    "id" TEXT NOT NULL,
    "question" TEXT NOT NULL,
    "answers" TEXT[],
    "expectedAnswers" TEXT[],
    "isMultipleAnswers" BOOLEAN NOT NULL DEFAULT true,
    "isMultipleExpectedAnswers" BOOLEAN NOT NULL DEFAULT false,
    "image" TEXT,

    CONSTRAINT "RuleQuestion_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "APRAnswersProjection" (
    "id" TEXT NOT NULL,
    "questions" JSONB[],
    "service" JSONB NOT NULL,
    "activityType" JSONB NOT NULL,
    "activityFailed" BOOLEAN NOT NULL,
    "company" JSONB,
    "serviceNote" TEXT,
    "signatures" JSONB,
    "startDateIn" TIMESTAMP(3),
    "endDateIn" TIMESTAMP(3),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "APRAnswersProjection_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "QuestionsOnTemplates" (
    "templateId" TEXT NOT NULL,
    "questionId" TEXT NOT NULL,

    CONSTRAINT "QuestionsOnTemplates_pkey" PRIMARY KEY ("templateId","questionId")
);

-- CreateTable
CREATE TABLE "ActivityType" (
    "id" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "ActivityType_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "ActivityTypesOnInfractions" (
    "activityTypeId" TEXT NOT NULL,
    "infractionId" TEXT NOT NULL,

    CONSTRAINT "ActivityTypesOnInfractions_pkey" PRIMARY KEY ("activityTypeId","infractionId")
);

-- CreateTable
CREATE TABLE "Class" (
    "id" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "Class_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "NeuralNetwork" (
    "id" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "description" TEXT,
    "type" TEXT NOT NULL,
    "model" TEXT NOT NULL,
    "weight" TEXT NOT NULL,
    "weightFileName" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "NeuralNetwork_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "ClassesOnNeuralNetworks" (
    "classId" TEXT NOT NULL,
    "neuralNetworkId" TEXT NOT NULL,

    CONSTRAINT "ClassesOnNeuralNetworks_pkey" PRIMARY KEY ("classId","neuralNetworkId")
);

-- CreateTable
CREATE TABLE "ActuatorsOnNeuralNetworks" (
    "actuatorId" TEXT NOT NULL,
    "neuralNetworkId" TEXT NOT NULL,

    CONSTRAINT "ActuatorsOnNeuralNetworks_pkey" PRIMARY KEY ("actuatorId","neuralNetworkId")
);

-- CreateTable
CREATE TABLE "Actuator" (
    "id" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "type" "ActuatorType" NOT NULL DEFAULT 'SMART_WATCH',
    "metadata" JSONB,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "Actuator_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "ActivityTypesOnNeuralNetworks" (
    "activityTypeId" TEXT NOT NULL,
    "neuralNetworkId" TEXT NOT NULL,

    CONSTRAINT "ActivityTypesOnNeuralNetworks_pkey" PRIMARY KEY ("activityTypeId","neuralNetworkId")
);

-- CreateTable
CREATE TABLE "InfractionSeverityScore" (
    "id" TEXT NOT NULL,
    "type" "InfractionSeverity" NOT NULL,
    "score" INTEGER NOT NULL,
    "updatedAt" TIMESTAMP(3) NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "InfractionSeverityScore_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Infraction" (
    "id" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "type" "InfractionSeverity" NOT NULL,
    "shortcut" TEXT,
    "image" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,
    "infractionLabelId" TEXT,

    CONSTRAINT "Infraction_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "InfractionLabel" (
    "id" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "shortcut" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "InfractionLabel_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "SmacAnswersProjection" (
    "id" TEXT NOT NULL,
    "videoName" TEXT,
    "videoType" TEXT,
    "activityType" JSONB,
    "activityDate" TIMESTAMP(3) NOT NULL,
    "analysisDate" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "isRiskArea" BOOLEAN NOT NULL DEFAULT false,
    "controlNumber" TEXT,
    "analysisTime" TEXT,
    "team" JSONB,
    "company" JSONB,
    "location" TEXT,
    "status" TEXT,
    "infractionLabels" JSONB[],
    "isFinished" BOOLEAN NOT NULL DEFAULT false,
    "owner" TEXT,
    "service" JSONB,
    "finishedAt" TIMESTAMP(3),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "SmacAnswersProjection_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "SmacAnswersEvent" (
    "id" TEXT NOT NULL,
    "streamId" TEXT NOT NULL,
    "type" TEXT NOT NULL,
    "payload" JSONB NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "version" INTEGER NOT NULL,
    "actor" TEXT,

    CONSTRAINT "SmacAnswersEvent_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "companies" (
    "id" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "code" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,
    "smacFormId" TEXT,

    CONSTRAINT "companies_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "localities" (
    "id" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "localities_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "companiesOnLocalities" (
    "companyId" TEXT NOT NULL,
    "localityId" TEXT NOT NULL,

    CONSTRAINT "companiesOnLocalities_pkey" PRIMARY KEY ("companyId","localityId")
);

-- CreateTable
CREATE TABLE "processes" (
    "id" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "processes_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "camerasStatus" (
    "id" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "camerasStatus_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "camerasModel" (
    "id" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "provider" TEXT NOT NULL,
    "type" "CameraType" NOT NULL DEFAULT 'TWO_DIMENSIONAL',
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "camerasModel_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "smacForms" (
    "id" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "smacForms_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "smacFormSections" (
    "id" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "smacFormSections_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "smacFormSectionsOnSmacFormSections" (
    "id" TEXT NOT NULL,
    "questionId" TEXT NOT NULL,
    "questionOrder" INTEGER NOT NULL,
    "sectionId" TEXT NOT NULL,
    "sectionOrder" INTEGER NOT NULL,
    "smacFormId" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "smacFormSectionsOnSmacFormSections_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "smacFormQuestions" (
    "id" TEXT NOT NULL,
    "question" TEXT NOT NULL,
    "smacFormQuestionTypeId" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "smacFormQuestions_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "activityTypesOnSmacFormQuestions" (
    "id" TEXT NOT NULL,
    "smacFormQuestionId" TEXT NOT NULL,
    "activityTypeId" TEXT NOT NULL,

    CONSTRAINT "activityTypesOnSmacFormQuestions_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "infractionsOnSmacFormQuestions" (
    "id" TEXT NOT NULL,
    "smacFormQuestionId" TEXT NOT NULL,
    "infractionId" TEXT NOT NULL,

    CONSTRAINT "infractionsOnSmacFormQuestions_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "smacFormQuestionTypes" (
    "id" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "smacFormQuestionTypes_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "smacFormAnswers" (
    "id" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "smacFormAnswers_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "smacFormAnswersOnSmacFormQuestions" (
    "id" TEXT NOT NULL,
    "smacFormQuestionId" TEXT NOT NULL,
    "smacFormAnswerId" TEXT NOT NULL,

    CONSTRAINT "smacFormAnswersOnSmacFormQuestions_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "regimes" (
    "id" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "regimes_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "companiesOnRegimes" (
    "id" TEXT NOT NULL,
    "companyId" TEXT NOT NULL,
    "regimeId" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "companiesOnRegimes_pkey" PRIMARY KEY ("companyId","regimeId","id")
);

-- CreateTable
CREATE TABLE "activityTypesOnRegimes" (
    "id" TEXT NOT NULL,
    "activityTypeId" TEXT NOT NULL,
    "regimeId" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "activityTypesOnRegimes_pkey" PRIMARY KEY ("activityTypeId","regimeId","id")
);

-- CreateTable
CREATE TABLE "fullAPRs" (
    "id" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "minOfSignatures" INTEGER NOT NULL,
    "companyId" TEXT NOT NULL,
    "regimeId" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "fullAPRs_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "fullAPRAnswerTypes" (
    "id" TEXT NOT NULL,
    "type" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "fullAPRAnswerTypes_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "fullAPRSections" (
    "id" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "fullAPRSections_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "fullAPRQuestions" (
    "id" TEXT NOT NULL,
    "question" TEXT NOT NULL,
    "image" TEXT,
    "popupMessage" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,
    "answerTypeId" TEXT NOT NULL,

    CONSTRAINT "fullAPRQuestions_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "fullAPRAnswers" (
    "id" TEXT NOT NULL,
    "answer" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "fullAPRAnswers_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "fullAPRAnswersOnFullAPRQuestions" (
    "id" TEXT NOT NULL,
    "questionId" TEXT NOT NULL,
    "answerId" TEXT NOT NULL,
    "expectedAnswer" BOOLEAN NOT NULL DEFAULT false,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "fullAPRAnswersOnFullAPRQuestions_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "Account_provider_providerAccountId_key" ON "Account"("provider", "providerAccountId");

-- CreateIndex
CREATE UNIQUE INDEX "User_email_key" ON "User"("email");

-- CreateIndex
CREATE UNIQUE INDEX "ApiKey_key_key" ON "ApiKey"("key");

-- CreateIndex
CREATE UNIQUE INDEX "ApiKey_userId_key" ON "ApiKey"("userId");

-- CreateIndex
CREATE UNIQUE INDEX "VerificationToken_token_key" ON "VerificationToken"("token");

-- CreateIndex
CREATE UNIQUE INDEX "VerificationToken_identifier_token_key" ON "VerificationToken"("identifier", "token");

-- CreateIndex
CREATE UNIQUE INDEX "Source_name_key" ON "Source"("name");

-- CreateIndex
CREATE UNIQUE INDEX "Team_name_key" ON "Team"("name");

-- CreateIndex
CREATE UNIQUE INDEX "Professional_userId_key" ON "Professional"("userId");

-- CreateIndex
CREATE UNIQUE INDEX "ServiceProjection_name_activityType_key" ON "ServiceProjection"("name", "activityType");

-- CreateIndex
CREATE INDEX "ServiceEvent_streamId_idx" ON "ServiceEvent"("streamId");

-- CreateIndex
CREATE UNIQUE INDEX "ServiceEvent_version_streamId_key" ON "ServiceEvent"("version", "streamId");

-- CreateIndex
CREATE UNIQUE INDEX "RuleTemplate_activityTypeId_key" ON "RuleTemplate"("activityTypeId");

-- CreateIndex
CREATE UNIQUE INDEX "RuleQuestion_question_key" ON "RuleQuestion"("question");

-- CreateIndex
CREATE UNIQUE INDEX "ActivityType_name_key" ON "ActivityType"("name");

-- CreateIndex
CREATE UNIQUE INDEX "Class_name_key" ON "Class"("name");

-- CreateIndex
CREATE UNIQUE INDEX "NeuralNetwork_name_key" ON "NeuralNetwork"("name");

-- CreateIndex
CREATE UNIQUE INDEX "Actuator_name_key" ON "Actuator"("name");

-- CreateIndex
CREATE UNIQUE INDEX "InfractionSeverityScore_type_key" ON "InfractionSeverityScore"("type");

-- CreateIndex
CREATE UNIQUE INDEX "Infraction_name_key" ON "Infraction"("name");

-- CreateIndex
CREATE UNIQUE INDEX "Infraction_shortcut_key" ON "Infraction"("shortcut");

-- CreateIndex
CREATE UNIQUE INDEX "InfractionLabel_name_key" ON "InfractionLabel"("name");

-- CreateIndex
CREATE UNIQUE INDEX "InfractionLabel_shortcut_key" ON "InfractionLabel"("shortcut");

-- CreateIndex
CREATE INDEX "SmacAnswersEvent_streamId_idx" ON "SmacAnswersEvent"("streamId");

-- CreateIndex
CREATE UNIQUE INDEX "SmacAnswersEvent_version_streamId_key" ON "SmacAnswersEvent"("version", "streamId");

-- CreateIndex
CREATE UNIQUE INDEX "companies_name_key" ON "companies"("name");

-- CreateIndex
CREATE UNIQUE INDEX "companies_code_key" ON "companies"("code");

-- CreateIndex
CREATE UNIQUE INDEX "localities_name_key" ON "localities"("name");

-- CreateIndex
CREATE UNIQUE INDEX "processes_name_key" ON "processes"("name");

-- CreateIndex
CREATE UNIQUE INDEX "camerasStatus_name_key" ON "camerasStatus"("name");

-- CreateIndex
CREATE UNIQUE INDEX "camerasModel_name_key" ON "camerasModel"("name");

-- CreateIndex
CREATE UNIQUE INDEX "smacFormSectionsOnSmacFormSections_smacFormId_sectionId_que_key" ON "smacFormSectionsOnSmacFormSections"("smacFormId", "sectionId", "questionId");

-- CreateIndex
CREATE UNIQUE INDEX "smacFormQuestions_question_key" ON "smacFormQuestions"("question");

-- CreateIndex
CREATE UNIQUE INDEX "activityTypesOnSmacFormQuestions_smacFormQuestionId_activit_key" ON "activityTypesOnSmacFormQuestions"("smacFormQuestionId", "activityTypeId");

-- CreateIndex
CREATE UNIQUE INDEX "infractionsOnSmacFormQuestions_smacFormQuestionId_infractio_key" ON "infractionsOnSmacFormQuestions"("smacFormQuestionId", "infractionId");

-- CreateIndex
CREATE UNIQUE INDEX "smacFormQuestionTypes_name_key" ON "smacFormQuestionTypes"("name");

-- CreateIndex
CREATE UNIQUE INDEX "smacFormAnswers_name_key" ON "smacFormAnswers"("name");

-- CreateIndex
CREATE UNIQUE INDEX "smacFormAnswersOnSmacFormQuestions_smacFormAnswerId_smacFor_key" ON "smacFormAnswersOnSmacFormQuestions"("smacFormAnswerId", "smacFormQuestionId");

-- CreateIndex
CREATE UNIQUE INDEX "regimes_name_key" ON "regimes"("name");

-- CreateIndex
CREATE UNIQUE INDEX "fullAPRs_name_key" ON "fullAPRs"("name");

-- CreateIndex
CREATE UNIQUE INDEX "fullAPRAnswerTypes_type_key" ON "fullAPRAnswerTypes"("type");

-- CreateIndex
CREATE UNIQUE INDEX "fullAPRSections_name_key" ON "fullAPRSections"("name");

-- CreateIndex
CREATE UNIQUE INDEX "fullAPRQuestions_question_key" ON "fullAPRQuestions"("question");

-- CreateIndex
CREATE UNIQUE INDEX "fullAPRAnswers_answer_key" ON "fullAPRAnswers"("answer");

-- CreateIndex
CREATE UNIQUE INDEX "fullAPRAnswersOnFullAPRQuestions_questionId_answerId_key" ON "fullAPRAnswersOnFullAPRQuestions"("questionId", "answerId");

-- AddForeignKey
ALTER TABLE "Account" ADD CONSTRAINT "Account_userId_fkey" FOREIGN KEY ("userId") REFERENCES "User"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "User" ADD CONSTRAINT "User_teamId_fkey" FOREIGN KEY ("teamId") REFERENCES "Team"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "User" ADD CONSTRAINT "User_deviceId_fkey" FOREIGN KEY ("deviceId") REFERENCES "devices"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ApiKey" ADD CONSTRAINT "ApiKey_userId_fkey" FOREIGN KEY ("userId") REFERENCES "User"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Team" ADD CONSTRAINT "Team_localityId_fkey" FOREIGN KEY ("localityId") REFERENCES "localities"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Team" ADD CONSTRAINT "Team_companyId_fkey" FOREIGN KEY ("companyId") REFERENCES "companies"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Team" ADD CONSTRAINT "Team_processId_fkey" FOREIGN KEY ("processId") REFERENCES "processes"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Team" ADD CONSTRAINT "Team_sourceId_fkey" FOREIGN KEY ("sourceId") REFERENCES "Source"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ProfessionalsOnTeams" ADD CONSTRAINT "ProfessionalsOnTeams_teamId_fkey" FOREIGN KEY ("teamId") REFERENCES "Team"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ProfessionalsOnTeams" ADD CONSTRAINT "ProfessionalsOnTeams_professionalId_fkey" FOREIGN KEY ("professionalId") REFERENCES "Professional"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Professional" ADD CONSTRAINT "Professional_userId_fkey" FOREIGN KEY ("userId") REFERENCES "User"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "RuleTemplate" ADD CONSTRAINT "RuleTemplate_activityTypeId_fkey" FOREIGN KEY ("activityTypeId") REFERENCES "ActivityType"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "QuestionsOnTemplates" ADD CONSTRAINT "QuestionsOnTemplates_templateId_fkey" FOREIGN KEY ("templateId") REFERENCES "RuleTemplate"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "QuestionsOnTemplates" ADD CONSTRAINT "QuestionsOnTemplates_questionId_fkey" FOREIGN KEY ("questionId") REFERENCES "RuleQuestion"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ActivityTypesOnInfractions" ADD CONSTRAINT "ActivityTypesOnInfractions_activityTypeId_fkey" FOREIGN KEY ("activityTypeId") REFERENCES "ActivityType"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ActivityTypesOnInfractions" ADD CONSTRAINT "ActivityTypesOnInfractions_infractionId_fkey" FOREIGN KEY ("infractionId") REFERENCES "Infraction"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ClassesOnNeuralNetworks" ADD CONSTRAINT "ClassesOnNeuralNetworks_classId_fkey" FOREIGN KEY ("classId") REFERENCES "Class"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ClassesOnNeuralNetworks" ADD CONSTRAINT "ClassesOnNeuralNetworks_neuralNetworkId_fkey" FOREIGN KEY ("neuralNetworkId") REFERENCES "NeuralNetwork"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ActuatorsOnNeuralNetworks" ADD CONSTRAINT "ActuatorsOnNeuralNetworks_actuatorId_fkey" FOREIGN KEY ("actuatorId") REFERENCES "Actuator"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ActuatorsOnNeuralNetworks" ADD CONSTRAINT "ActuatorsOnNeuralNetworks_neuralNetworkId_fkey" FOREIGN KEY ("neuralNetworkId") REFERENCES "NeuralNetwork"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ActivityTypesOnNeuralNetworks" ADD CONSTRAINT "ActivityTypesOnNeuralNetworks_activityTypeId_fkey" FOREIGN KEY ("activityTypeId") REFERENCES "ActivityType"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ActivityTypesOnNeuralNetworks" ADD CONSTRAINT "ActivityTypesOnNeuralNetworks_neuralNetworkId_fkey" FOREIGN KEY ("neuralNetworkId") REFERENCES "NeuralNetwork"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Infraction" ADD CONSTRAINT "Infraction_infractionLabelId_fkey" FOREIGN KEY ("infractionLabelId") REFERENCES "InfractionLabel"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "companies" ADD CONSTRAINT "companies_smacFormId_fkey" FOREIGN KEY ("smacFormId") REFERENCES "smacForms"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "companiesOnLocalities" ADD CONSTRAINT "companiesOnLocalities_companyId_fkey" FOREIGN KEY ("companyId") REFERENCES "companies"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "companiesOnLocalities" ADD CONSTRAINT "companiesOnLocalities_localityId_fkey" FOREIGN KEY ("localityId") REFERENCES "localities"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "smacFormSectionsOnSmacFormSections" ADD CONSTRAINT "smacFormSectionsOnSmacFormSections_questionId_fkey" FOREIGN KEY ("questionId") REFERENCES "smacFormQuestions"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "smacFormSectionsOnSmacFormSections" ADD CONSTRAINT "smacFormSectionsOnSmacFormSections_sectionId_fkey" FOREIGN KEY ("sectionId") REFERENCES "smacFormSections"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "smacFormSectionsOnSmacFormSections" ADD CONSTRAINT "smacFormSectionsOnSmacFormSections_smacFormId_fkey" FOREIGN KEY ("smacFormId") REFERENCES "smacForms"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "smacFormQuestions" ADD CONSTRAINT "smacFormQuestions_smacFormQuestionTypeId_fkey" FOREIGN KEY ("smacFormQuestionTypeId") REFERENCES "smacFormQuestionTypes"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "activityTypesOnSmacFormQuestions" ADD CONSTRAINT "activityTypesOnSmacFormQuestions_activityTypeId_fkey" FOREIGN KEY ("activityTypeId") REFERENCES "ActivityType"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "activityTypesOnSmacFormQuestions" ADD CONSTRAINT "activityTypesOnSmacFormQuestions_smacFormQuestionId_fkey" FOREIGN KEY ("smacFormQuestionId") REFERENCES "smacFormQuestions"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "infractionsOnSmacFormQuestions" ADD CONSTRAINT "infractionsOnSmacFormQuestions_smacFormQuestionId_fkey" FOREIGN KEY ("smacFormQuestionId") REFERENCES "smacFormQuestions"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "infractionsOnSmacFormQuestions" ADD CONSTRAINT "infractionsOnSmacFormQuestions_infractionId_fkey" FOREIGN KEY ("infractionId") REFERENCES "Infraction"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "smacFormAnswersOnSmacFormQuestions" ADD CONSTRAINT "smacFormAnswersOnSmacFormQuestions_smacFormQuestionId_fkey" FOREIGN KEY ("smacFormQuestionId") REFERENCES "smacFormQuestions"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "smacFormAnswersOnSmacFormQuestions" ADD CONSTRAINT "smacFormAnswersOnSmacFormQuestions_smacFormAnswerId_fkey" FOREIGN KEY ("smacFormAnswerId") REFERENCES "smacFormAnswers"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "companiesOnRegimes" ADD CONSTRAINT "companiesOnRegimes_companyId_fkey" FOREIGN KEY ("companyId") REFERENCES "companies"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "companiesOnRegimes" ADD CONSTRAINT "companiesOnRegimes_regimeId_fkey" FOREIGN KEY ("regimeId") REFERENCES "regimes"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "activityTypesOnRegimes" ADD CONSTRAINT "activityTypesOnRegimes_regimeId_fkey" FOREIGN KEY ("regimeId") REFERENCES "regimes"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "activityTypesOnRegimes" ADD CONSTRAINT "activityTypesOnRegimes_activityTypeId_fkey" FOREIGN KEY ("activityTypeId") REFERENCES "ActivityType"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "fullAPRs" ADD CONSTRAINT "fullAPRs_companyId_fkey" FOREIGN KEY ("companyId") REFERENCES "companies"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "fullAPRs" ADD CONSTRAINT "fullAPRs_regimeId_fkey" FOREIGN KEY ("regimeId") REFERENCES "regimes"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "fullAPRQuestions" ADD CONSTRAINT "fullAPRQuestions_answerTypeId_fkey" FOREIGN KEY ("answerTypeId") REFERENCES "fullAPRAnswerTypes"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "fullAPRAnswersOnFullAPRQuestions" ADD CONSTRAINT "fullAPRAnswersOnFullAPRQuestions_questionId_fkey" FOREIGN KEY ("questionId") REFERENCES "fullAPRQuestions"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "fullAPRAnswersOnFullAPRQuestions" ADD CONSTRAINT "fullAPRAnswersOnFullAPRQuestions_answerId_fkey" FOREIGN KEY ("answerId") REFERENCES "fullAPRAnswers"("id") ON DELETE CASCADE ON UPDATE CASCADE;
