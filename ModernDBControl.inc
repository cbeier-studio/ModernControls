  private
    FBinding: TModernFieldBinding;
    function GetDataSource: TDataSource;
    function GetDataField: string;
    function GetField: TField;
    procedure SetDataSource(AValue: TDataSource);
    procedure SetDataField(const AValue: string);
    procedure CMGetDataLink(var Message: TLMessage); message CM_GETDATALINK;
    procedure LoadField(Sender: TObject);
    function GetDBReadOnly: Boolean;
    procedure SetDBReadOnly(AValue: Boolean);
    procedure StoreField(Sender: TObject);
  protected
    procedure Loaded; override;
    procedure Notification(AComponent: TComponent; Operation: TOperation); override;
    function AcceptValueChange: Boolean; override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    function ExecuteAction(AAction: TBasicAction): Boolean; override;
    function UpdateAction(AAction: TBasicAction): Boolean; override;
    property Field: TField read GetField;
  published
    property DataSource: TDataSource read GetDataSource write SetDataSource;
    property DataField: string read GetDataField write SetDataField;
    property ReadOnly: Boolean read GetDBReadOnly write SetDBReadOnly default False;
