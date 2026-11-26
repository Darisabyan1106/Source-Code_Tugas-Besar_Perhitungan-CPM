clc;
clear;
close all;

fprintf('========================================\n');
fprintf('       CRITICAL PATH METHOD (CPM)\n');
fprintf('========================================\n');

%% 1. DATA AKTIVITAS

nama = ["A";"B";"C";"D";"E";"F";"G";"H"; ...
        "I";"J";"K";"L";"M";"N";"O";"P"];

durasi = [14;14;13;13;14;14;13;8;9;26;35;12;38;11;26;33];

pred = {
    {}
    {'A'}
    {'B'}
    {'C'}
    {'D'}
    {'E'}
    {'F'}
    {'G'}
    {'D'}
    {'D'}
    {'I','J'}
    {'K'}
    {'L'}
    {'M'}
    {'N'}
    {'O','H'}
};

n = length(nama);

succ = cell(n,1);

%% 2. MEMBENTUK SUCCESSOR

for i = 1:n

    for j = 1:length(pred{i})

        idx = find(nama == string(pred{i}{j}),1);

        if isempty(idx)
            error('Predecessor tidak ditemukan.');
        end

        succ{idx} = [succ{idx},i];

    end

end

%% 3. TOPOLOGICAL SORT

indegree = zeros(n,1);

for i = 1:n
    indegree(i) = length(pred{i});
end

queue = find(indegree == 0)';
urutan = [];

while ~isempty(queue)

    u = queue(1);
    queue(1) = [];

    urutan = [urutan,u];

    for v = succ{u}

        indegree(v) = indegree(v)-1;

        if indegree(v) == 0
            queue = [queue,v];
        end

    end

end

if length(urutan) ~= n
    error('Jaringan memiliki siklus!');
end

%% 4. FORWARD PASS

ES = zeros(n,1);
EF = zeros(n,1);

for k = 1:n

    u = urutan(k);

    for j = 1:length(pred{u})

        idx = find(nama == string(pred{u}{j}),1);

        ES(u) = max(ES(u),EF(idx));

    end

    EF(u) = ES(u)+durasi(u);

end

projectDuration = max(EF);

%% 5. BACKWARD PASS

LS = zeros(n,1);
LF = zeros(n,1);

for k = n:-1:1

    u = urutan(k);

    if isempty(succ{u})

        LF(u) = projectDuration;

    else

        LF(u) = min(LS(succ{u}));

    end

    LS(u) = LF(u)-durasi(u);

end

%% 6. TOTAL FLOAT DAN STATUS

TF = LS-ES;

status = strings(n,1);

for i = 1:n

    if abs(TF(i)) < 1e-9
        TF(i) = 0;
        status(i) = "Kritis";
    else
        status(i) = "Nonkritis";
    end

end

%% 7. MENGUBAH PREDECESSOR MENJADI STRING

predecessor = strings(n,1);

for i = 1:n

    if isempty(pred{i})

        predecessor(i) = "-";

    else

        predecessor(i) = strjoin(string(pred{i}), ", ");

    end

end

%% 8. TABEL HASIL CPM

Aktivitas = nama;
Durasi = durasi;
Predecessor = predecessor;
ES = ES;
EF = EF;
LS = LS;
LF = LF;
TF = TF;
Status = status;

Hasil = table(Aktivitas,Durasi,Predecessor,ES,EF,LS,LF,TF,Status);

fprintf('\n========================================\n');
fprintf('          HASIL PERHITUNGAN CPM\n');
fprintf('========================================\n');

disp(Hasil);

fprintf('Durasi proyek = %.2f hari\n',projectDuration);

fprintf('\nAktivitas kritis:\n');
disp(Aktivitas(TF==0)');

%% 9. MENAMPILKAN SEMUA LINTASAN KRITIS

fprintf('\nLintasan kritis:\n');

jalur = {};

for i = 1:n

    if isempty(pred{i}) && TF(i) == 0

        jalur = telusuri(i, string(nama(i)), ...
                         succ, TF, ES, EF, nama, ...
                         jalur, projectDuration);

    end

end

for i = 1:length(jalur)
    disp(jalur{i});
end

%% FUNGSI UNTUK MENCARI LINTASAN KRITIS

function hasil = telusuri(u,path,succ,TF,ES,EF,nama,hasil,projectDuration)

    if isempty(succ{u})

        if abs(EF(u)-projectDuration)<1e-9
            hasil{end+1} = char(path);
        end

        return;

    end

    for v = succ{u}

        if TF(v)==0 && TF(u)==0 && abs(EF(u)-ES(v))<1e-9

            hasil = telusuri(v,path+" -> "+nama(v), ...
                succ,TF,ES,EF,nama,hasil,projectDuration);

        end

    end

end