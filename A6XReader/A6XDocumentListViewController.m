// lang: objc ? file: ios/A6XReader/A6XReader/A6XDocumentListViewController.m ? alvo: iPad4 iOS 10.3.x armv7
#import "A6XDocumentListViewController.h"
#import "A6XReaderViewController.h"

@interface A6XDocumentListViewController ()
@property (nonatomic, strong) NSMutableArray *files;
@property (nonatomic, strong) NSString *docsDir;
@end

@implementation A6XDocumentListViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"A6X Reader";
    self.docsDir = [NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES) firstObject];
    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemRefresh target:self action:@selector(reloadFiles)];
    self.navigationItem.leftBarButtonItem = [[UIBarButtonItem alloc] initWithTitle:@"Ajuda" style:UIBarButtonItemStylePlain target:self action:@selector(showHelp)];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(reloadFiles) name:@"A6XDocumentsChanged" object:nil];
    [self reloadFiles];
}

- (void)dealloc { [[NSNotificationCenter defaultCenter] removeObserver:self]; }

- (void)reloadFiles {
    NSFileManager *fm = [NSFileManager defaultManager];
    NSArray *all = [fm contentsOfDirectoryAtPath:self.docsDir error:nil] ?: @[];
    NSMutableArray *pdfs = [NSMutableArray array];
    for (NSString *name in all) {
        if ([[name.pathExtension lowercaseString] isEqualToString:@"pdf"]) [pdfs addObject:name];
    }
    [pdfs sortUsingSelector:@selector(localizedCaseInsensitiveCompare:)];
    self.files = pdfs;
    [self.tableView reloadData];
    if (self.files.count == 0) {
        self.tableView.backgroundView = [self emptyView];
    } else {
        self.tableView.backgroundView = nil;
    }
}

- (UIView *)emptyView {
    UILabel *l = [[UILabel alloc] initWithFrame:self.tableView.bounds];
    l.numberOfLines = 0;
    l.textAlignment = NSTextAlignmentCenter;
    l.textColor = [UIColor grayColor];
    l.text = @"Nenhum PDF.\n\nPasse PDFs pelo iTunes:\niPad > Compartilhamento de Arquivos > A6X Reader > arrastar PDF.\n\nDepois toque em Atualizar.";
    return l;
}

- (void)showHelp {
    NSString *msg = @"Passar PDFs (USB):\n1) PC: abra iTunes\n2) Clique no iPad\n3) Compartilhamento de Arquivos\n4) A6X Reader\n5) Arraste PDFs para Documentos\n\nAnota??o:\n- Caneta/Marca-texto/Borracha\n- 1 dedo desenha (2 dedos movem)\n- Rejeitar palma por raio do toque\n- Desfazer/Limpar p?gina\n- Salva autom?tico (.a6xann.json)\n\nSe usar caneta capacitiva, ative '1 dedo desenha' e ajuste 'Palma'.";
    UIAlertController *a = [UIAlertController alertControllerWithTitle:@"Ajuda" message:msg preferredStyle:UIAlertControllerStyleAlert];
    [a addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:nil]];
    [self presentViewController:a animated:YES completion:nil];
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section { return self.files.count; }

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    static NSString *cid = @"cell";
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cid];
    if (!cell) cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:cid];
    NSString *name = self.files[indexPath.row];
    NSString *path = [self.docsDir stringByAppendingPathComponent:name];
    NSDictionary *attrs = [[NSFileManager defaultManager] attributesOfItemAtPath:path error:nil];
    unsigned long long size = [attrs fileSize];
    cell.textLabel.text = name;
    cell.textLabel.numberOfLines = 2;
    cell.detailTextLabel.text = [NSString stringWithFormat:@"%.1f MB", size / (1024.0 * 1024.0)];
    cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    NSString *name = self.files[indexPath.row];
    NSString *path = [self.docsDir stringByAppendingPathComponent:name];
    A6XReaderViewController *vc = [[A6XReaderViewController alloc] initWithPDFPath:path];
    [self.navigationController pushViewController:vc animated:YES];
}

- (void)tableView:(UITableView *)tableView commitEditingStyle:(UITableViewCellEditingStyle)editingStyle forRowAtIndexPath:(NSIndexPath *)indexPath {
    if (editingStyle != UITableViewCellEditingStyleDelete) return;
    NSString *name = self.files[indexPath.row];
    NSString *path = [self.docsDir stringByAppendingPathComponent:name];
    [[NSFileManager defaultManager] removeItemAtPath:path error:nil];
    NSString *side = [[path stringByDeletingPathExtension] stringByAppendingPathExtension:@"a6xann.json"];
    [[NSFileManager defaultManager] removeItemAtPath:side error:nil];
    [self.files removeObjectAtIndex:indexPath.row];
    [tableView deleteRowsAtIndexPaths:@[indexPath] withRowAnimation:UITableViewRowAnimationAutomatic];
    if (self.files.count == 0) self.tableView.backgroundView = [self emptyView];
}
@end
